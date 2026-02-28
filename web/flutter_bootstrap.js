{{flutter_js}}
{{flutter_build_config}}

// 読み込み完了時に #loading を非表示
function hideLoading() {
  var el = document.getElementById('loading');
  if (el) el.style.display = 'none';
}
setTimeout(hideLoading, 15000);

_flutter.loader.load({
  onEntrypointLoaded: async function(engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    // 初回フレーム描画を待ってから非表示
    requestAnimationFrame(function() {
      requestAnimationFrame(function() {
        hideLoading();
      });
    });
  }
});
