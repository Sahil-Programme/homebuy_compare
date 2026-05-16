{{flutter_js}}
{{flutter_build_config}}

(() => {
const appLoader = document.getElementById('app-loader');
const appLoaderStatus = document.getElementById('app-loader-status');

function setLoaderStatus(text) {
  if (appLoaderStatus) {
    appLoaderStatus.textContent = text;
  }
}

function hideLoader() {
  if (!appLoader || appLoader.classList.contains('is-hidden')) {
    return;
  }

  appLoader.classList.add('is-hidden');
  window.setTimeout(() => {
    appLoader.remove();
  }, 320);
}

window.setTimeout(hideLoader, 12000);

_flutter.loader.load({
  onEntrypointLoaded: async function(engineInitializer) {
    setLoaderStatus('Loading engine');
    const appRunner = await engineInitializer.initializeEngine();

    setLoaderStatus('Opening planner');
    await appRunner.runApp();
    hideLoader();
  }
});
})();
