import 'dart:ui' as ui;

Future<ui.FragmentProgram> loadPrismShader(String asset) async {
  try {
    return await ui.FragmentProgram.fromAsset('packages/prism_ui/$asset');
  } on Exception catch (error) {
    // Flutter bundles shaders at the root when this package is the app.
    if (!error.toString().contains('not found')) rethrow;
    return ui.FragmentProgram.fromAsset(asset);
  }
}
