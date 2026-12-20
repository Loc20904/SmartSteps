{{flutter_js}}
{{flutter_build_config}}

const bootState = window.smartStepsBoot;
bootState.status('Đang tải trò chơi…');
_flutter.loader.load({
  config: { canvasKitBaseUrl: 'canvaskit/' },
  onEntrypointLoaded: async initializer => {
    try {
      bootState.status('Đang chuẩn bị hình ảnh…');
      const engine = await initializer.initializeEngine();
      bootState.status('Miu sẵn sàng rồi…');
      await engine.runApp();
    } catch (error) {
      console.error(error);
      bootState.fail();
    }
  }
}).catch(bootState.fail);
window.flutterCanvasKitLoaded?.catch(bootState.fail);
