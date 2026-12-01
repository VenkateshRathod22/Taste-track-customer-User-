package com.app.tracks

import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * flutter_stripe requires a FragmentActivity host: its payment sheet and 3D
 * Secure challenge flows are presented as fragments, which FlutterActivity
 * cannot host.
 */
class MainActivity : FlutterFragmentActivity()
