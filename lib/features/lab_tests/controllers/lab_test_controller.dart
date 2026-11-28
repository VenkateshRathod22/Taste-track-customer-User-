import 'dart:async';

import 'package:get/get.dart';

import '../../../core/i18n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/orders/address_repository.dart';
import '../../../core/payments/models/payment_models.dart';
import '../../../core/payments/payment_repository.dart';
import '../../../core/money/money.dart';
import '../../../core/payments/payment_service.dart';
import '../../../core/payments/widgets/payment_method_picker.dart';
import '../../../core/payments/widgets/payment_processing_sheet.dart';
import '../models/lab_booking.dart';
import '../data/lab_test_repository.dart';
import '../models/lab_test.dart';
import '../models/lab_test_package.dart';

/// What happened when the customer confirmed a lab booking.
class LabBookingOutcome {
  const LabBookingOutcome({
    required this.result,
    this.orderId,
    this.orderNumber,
  });

  final PaymentResult result;

  /// Set once the booking exists server-side, even if paying it failed.
  final int? orderId;
  final String? orderNumber;
}

class LabTestController extends GetxController {
  LabTestController({
    LabTestRepository? repository,
    AddressRepository? addressRepository,
    PaymentRepository? paymentRepository,
    PaymentService? paymentService,
  })  : _repository = repository ?? Get.find<LabTestRepository>(),
        _addressRepository = addressRepository ?? Get.find<AddressRepository>(),
        _paymentRepository = paymentRepository ?? Get.find<PaymentRepository>(),
        _paymentService = paymentService ?? Get.find<PaymentService>();

  final LabTestRepository _repository;
  final AddressRepository _addressRepository;
  final PaymentRepository _paymentRepository;
  final PaymentService _paymentService;

  final tests = <LabTest>[].obs;
  final packages = <LabTestPackage>[].obs;
  final isLoading = true.obs;

  /// Why the catalog failed to load — shown with Retry, not as "no tests".
  final loadError = ''.obs;

  /// Text in the catalog search bar; filters the loaded catalog.
  final searchQuery = ''.obs;

  final selectedTestIds = <int>{}.obs;
  final selectedPackageIds = <int>{}.obs;

  final addresses = <SavedAddress>[].obs;
  final selectedAddressId = RxnInt();

  /// Slots come from the lab (GET /lab-tests/slots): its hours, capacity and
  /// timezone — the app never invents times.
  final availability = Rxn<LabAvailability>();
  final selectedSlot = Rxn<LabSlot>();
  final slotsError = ''.obs;

  /// The server's total for the selection (POST /lab-tests/quote).
  final serverQuote = Rxn<LabQuote>();

  final gateways = <PaymentGatewayOption>[].obs;
  final walletBalance = RxnDouble();

  /// The wallet's own currency, which can differ from the lab's.
  final walletCurrency = Rxn<CurrencyFormat>();
  final walletCrossCurrency = true.obs;
  final selectedMethod = Rxn<SelectedPaymentMethod>();
  final instructions = ''.obs;
  final isBooking = false.obs;

  /// Slot step: loading / failure of addresses + payment methods.
  final isLoadingSlotStep = false.obs;
  final slotStepError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      final catalog = await _repository.catalog();
      tests.assignAll(catalog.tests);
      packages.assignAll(catalog.packages);
    } on ApiException catch (e) {
      tests.clear();
      packages.clear();
      loadError.value = e.message;
    } catch (_) {
      tests.clear();
      packages.clear();
      loadError.value = l10n.labLoadError;
    } finally {
      isLoading.value = false;
    }
  }

  void setSearch(String query) => searchQuery.value = query;

  bool _matches(String name, String? description) {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        (description?.toLowerCase().contains(q) ?? false);
  }

  /// Tests matching the search box (all of them when it's empty).
  List<LabTest> get filteredTests =>
      tests.where((t) => _matches(t.name, t.description)).toList();

  /// Packages matching the search box by their own name/description or by
  /// any test they include.
  List<LabTestPackage> get filteredPackages => packages
      .where((p) =>
          _matches(p.name, p.description) ||
          p.tests.any((t) => _matches(t.name, t.description)))
      .toList();

  /// The selected package that already includes test [id], if any — the
  /// test can't be booked twice (the quote refuses it).
  LabTestPackage? packageCovering(int testId) => packages.firstWhereOrNull(
      (p) => selectedPackageIds.contains(p.id) && p.includes(testId));

  void toggleTest(int id) {
    if (selectedTestIds.remove(id)) return;
    if (packageCovering(id) != null) return;
    selectedTestIds.add(id);
  }

  /// Adds or removes a package. Adding drops single tests it already
  /// includes; a package that shares a test with another selected package
  /// isn't added — returns the message to show then, else null.
  String? togglePackage(int id) {
    if (selectedPackageIds.remove(id)) return null;
    final package = packages.firstWhereOrNull((p) => p.id == id);
    if (package != null) {
      final clash = packages.firstWhereOrNull((other) =>
          selectedPackageIds.contains(other.id) &&
          other.tests.any((t) => package.includes(t.id)));
      if (clash != null) return l10n.labPackageOverlap(clash.name);
      selectedTestIds.removeWhere(package.includes);
    }
    selectedPackageIds.add(id);
    return null;
  }

  int get selectionCount => selectedTestIds.length + selectedPackageIds.length;

  /// What the customer pays: the server's quote once loaded, else the sum
  /// of catalog prices while it loads.
  double get total => serverQuote.value?.total ?? catalogTotal;

  /// The lab's currency, from the quote (null: the market's).
  CurrencyFormat? get currency => serverQuote.value == null
      ? null
      : CurrencyFormat.resolve(serverQuote.value!.currency);

  double get catalogTotal {
    var sum = 0.0;
    for (final test in tests) {
      if (selectedTestIds.contains(test.id)) sum += test.price;
    }
    for (final package in packages) {
      if (selectedPackageIds.contains(package.id)) sum += package.price;
    }
    return sum;
  }

  bool get hasSelection => selectionCount > 0;

  Future<void> loadSlotStepData() async {
    isLoadingSlotStep.value = true;
    slotStepError.value = '';
    slotsError.value = '';
    final testIds = selectedTestIds.toList();
    final packageIds = selectedPackageIds.toList();
    try {
      final results = await Future.wait([
        _addressRepository.fetchAddresses(throwOnError: true),
        _paymentRepository.fetchMethods(),
      ]);
      addresses.assignAll(results[0] as List<SavedAddress>);
      final keep = addresses.any((a) => a.id == selectedAddressId.value);
      if (!keep) {
        selectedAddressId.value =
            addresses.firstWhereOrNull((a) => a.isDefault)?.id ??
                addresses.firstOrNull?.id;
      }

      final methods = results[1] as PaymentMethodsResponse;
      gateways.assignAll(methods.gateways);
      walletBalance.value = methods.walletBalance;
      walletCurrency.value = methods.walletCurrency;
      walletCrossCurrency.value = methods.crossCurrencyEnabled;
      selectedMethod.value ??= methods.gateways.isNotEmpty
          ? GatewayPayment(methods.gateways.first)
          : null;
    } on ApiException catch (e) {
      slotStepError.value = e.message;
    } catch (_) {
      slotStepError.value = l10n.labStepLoadError;
    }

    try {
      serverQuote.value =
          await _repository.quote(testIds: testIds, packageIds: packageIds);
      // Pick the wallet by default when it covers the booking and no
      // gateway is set up.
      if (selectedMethod.value == null && _walletCovers) {
        selectedMethod.value = const WalletPayment();
      }
    } on ApiException catch (e) {
      // 422 `selection`: a test booked twice (alone and in a package, or in
      // two packages) — the server's sentence says which.
      slotStepError.value =
          e.fieldErrors?['selection']?.firstOrNull ?? e.message;
      serverQuote.value = null;
    } catch (_) {}

    await loadSlots();
    isLoadingSlotStep.value = false;
  }

  Future<void> loadSlots() async {
    slotsError.value = '';
    try {
      final loaded = await _repository.slots(
        testIds: selectedTestIds.toList(),
        packageIds: selectedPackageIds.toList(),
      );
      availability.value = loaded;
      // A slot picked earlier may be gone (passed or full) meanwhile.
      final picked = selectedSlot.value;
      if (picked != null &&
          !loaded.slots.any((s) => s.available && s.start == picked.start)) {
        selectedSlot.value = null;
      }
    } on ApiException catch (e) {
      slotsError.value = e.message;
    } catch (_) {
      slotsError.value = l10n.labSlotsLoadError;
    }
  }

  /// The quote's wallet preview decides (it converts across currencies);
  /// without one, only a same-currency balance is compared.
  bool get _walletCovers {
    final balance = walletBalance.value;
    if (balance == null) return false;
    return WalletOptionState.evaluate(
      balance: balance,
      walletCurrency: walletCurrency.value ?? Money.marketFormat,
      orderTotal: total,
      orderCurrency: currency,
      charge: serverQuote.value?.wallet,
      crossCurrencyEnabled: walletCrossCurrency.value,
    ).enabled;
  }

  void selectAddress(int id) => selectedAddressId.value = id;
  void selectSlot(LabSlot slot) {
    if (slot.available) selectedSlot.value = slot;
  }

  void selectMethod(SelectedPaymentMethod method) =>
      selectedMethod.value = method;

  bool get canConfirm =>
      hasSelection &&
      selectedSlot.value != null &&
      selectedAddressId.value != null &&
      selectedMethod.value != null &&
      (selectedMethod.value is! WalletPayment || _walletCovers) &&
      !isBooking.value;

  Future<LabBookingOutcome?> confirmBooking() async {
    if (!canConfirm) return null;

    final slot = selectedSlot.value!;
    final method = selectedMethod.value!;
    if (!slot.start.isAfter(DateTime.now())) {
      selectedSlot.value = null;
      unawaited(loadSlots());
      return LabBookingOutcome(
          result: PaymentResult.failure(l10n.labSlotPassed));
    }

    isBooking.value = true;
    try {
      final LabBooking booking;
      try {
        booking = await _repository.book(
          testIds: selectedTestIds.toList(),
          packageIds: selectedPackageIds.toList(),
          slotStart: slot.start,
          slotEnd: slot.end,
          addressId: selectedAddressId.value,
          instructions: instructions.value,
          paymentMethod: method is WalletPayment ? 'wallet' : 'card',
        );
      } on ApiException catch (e) {
        // A full or passed slot: show the fresh list.
        if (e.fieldErrors?.containsKey('slot_start') ?? false) {
          selectedSlot.value = null;
          unawaited(loadSlots());
        }
        return LabBookingOutcome(result: PaymentResult.failure(e.message));
      }

      // From here the booking exists. Whatever the payment does, the
      // selection is spent — booking again would create a second order.
      selectedTestIds.clear();
      selectedPackageIds.clear();
      selectedSlot.value = null;
      instructions.value = '';

      if (method is! GatewayPayment) {
        return LabBookingOutcome(
          result: const PaymentResult(status: PaymentResultStatus.succeeded),
          orderId: booking.id,
          orderNumber: booking.number,
        );
      }

      final result = await settleOrWaitForPayment(
        await _paymentService.payForOrder(
            orderId: booking.id, option: method.option),
      );
      return LabBookingOutcome(
        result: result,
        orderId: booking.id,
        orderNumber: booking.number,
      );
    } catch (e) {
      return LabBookingOutcome(
          result: PaymentResult.failure(l10n.labBookFailed));
    } finally {
      isBooking.value = false;
    }
  }
}
