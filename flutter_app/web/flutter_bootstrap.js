{{flutter_js}}
{{flutter_build_config}}
_flutter.loader.load({
  config: { hostElement: document.getElementById('game'), canvasKitBaseUrl: 'canvaskit/' }
}).catch((error) => {
  console.error(error);
  loadFailed();
});
