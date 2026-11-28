# Adds the RapidOrderLiveActivity widget extension (the live order card on the
# lock screen) to Runner.xcodeproj, and limits simulator builds to arm64.
# Idempotent: re-running changes nothing. Run from apps/customer/ios:
#
#   ruby scripts/add_live_activity_target.rb
require 'xcodeproj'

NAME = 'RapidOrderLiveActivity'
TEAM = 'W847NX4BJ4'
BUNDLE_ID = "com.rapidmart.rapidmartCustomer.#{NAME}"

project = Xcodeproj::Project.open(File.expand_path('../Runner.xcodeproj', __dir__))
runner = project.targets.find { |t| t.name == 'Runner' } or abort 'no Runner target'

# Xcode 27's lipo rejects `-verify_arch arm64 x86_64` (more than one arch),
# which Flutter 3.38 runs for universal simulator builds. Simulator builds of
# the app's own targets are arm64-only (Apple-silicon Macs); device builds
# and the pods are unchanged.
project.targets.each do |target|
  target.build_configurations.each do |config|
    config.build_settings['EXCLUDED_ARCHS[sdk=iphonesimulator*]'] = 'x86_64'
  end
end

group = project.main_group.children.find { |c| c.display_name == NAME } ||
        project.main_group.new_group(NAME, NAME)
ref = lambda do |grp, path|
  grp.files.find { |f| f.path == path } || grp.new_reference(path)
end
widget_ref = ref.call(group, "#{NAME}.swift")
attributes_ref = ref.call(group, 'RapidOrderAttributes.swift')
ref.call(group, 'Info.plist')
ref.call(group, 'README.md')
xcconfig_ref = ref.call(group, "#{NAME}.xcconfig")

runner_group = project.main_group.children.find { |c| c.display_name == 'Runner' }
channel_ref = ref.call(runner_group, 'LiveActivityChannel.swift')

extension = project.targets.find { |t| t.name == NAME }
unless extension
  extension = project.new_target(:app_extension, NAME, :ios, '16.1', project.products_group, :swift)
  project.root_object.attributes['TargetAttributes'][extension.uuid] = { 'CreatedOnToolsVersion' => '16.0' }
end

extension.build_configurations.each do |config|
  config.base_configuration_reference = xcconfig_ref
  s = config.build_settings
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = BUNDLE_ID
  s['INFOPLIST_FILE'] = "#{NAME}/Info.plist"
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '16.1'
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1,2'
  s['DEVELOPMENT_TEAM'] = TEAM
  s['CODE_SIGN_STYLE'] = 'Automatic'
  s['SKIP_INSTALL'] = 'YES'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks', '@executable_path/../../Frameworks']
  s['SWIFT_EMIT_LOC_STRINGS'] = 'YES'
  s['EXCLUDED_ARCHS[sdk=iphonesimulator*]'] = 'x86_64'
end

add_source = lambda do |target, file_ref|
  next if target.source_build_phase.files_references.include?(file_ref)
  target.source_build_phase.add_file_reference(file_ref)
end
add_source.call(extension, widget_ref)
add_source.call(extension, attributes_ref)
add_source.call(runner, attributes_ref)
add_source.call(runner, channel_ref)

# ActivityKit and WidgetKit exist from iOS 16.1; Runner still runs on iOS 15,
# so it links ActivityKit weakly.
activity_kit = project.frameworks_group.files.find { |f| f.path&.end_with?('ActivityKit.framework') } ||
               project.frameworks_group.new_file('System/Library/Frameworks/ActivityKit.framework', :sdk_root)
unless runner.frameworks_build_phase.files_references.include?(activity_kit)
  runner.frameworks_build_phase.add_file_reference(activity_kit).settings = { 'ATTRIBUTES' => ['Weak'] }
end
%w[WidgetKit SwiftUI].each do |name|
  fw = project.frameworks_group.files.find { |f| f.path&.end_with?("#{name}.framework") } ||
       project.frameworks_group.new_file("System/Library/Frameworks/#{name}.framework", :sdk_root)
  extension.frameworks_build_phase.add_file_reference(fw) unless extension.frameworks_build_phase.files_references.include?(fw)
end

runner.add_dependency(extension) unless runner.dependencies.any? { |d| d.target == extension }

# Embedded next to ImageNotification (this phase already sits before Flutter's
# "Thin Binary" script, which avoids Xcode's build-cycle error).
embed = runner.copy_files_build_phases.find { |ph| ph.name == 'Embed Foundation Extensions' } or abort 'no embed phase'
unless embed.files_references.include?(extension.product_reference)
  embed.add_file_reference(extension.product_reference, true).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
end

project.save
puts "#{NAME}: target ready (#{extension.uuid})"
