{{flutter_js}}
{{flutter_build_config}}
const bundles = document.currentScript.dataset;
_flutter.loader.load({
  config: {
    hostElement: document.getElementById('game'),
    entryPointBaseUrl: bundles.app,
    canvasKitBaseUrl: bundles.engine || 'canvaskit/'
  }
}).catch((error) => {
  console.error(error);
  loadFailed();
});
