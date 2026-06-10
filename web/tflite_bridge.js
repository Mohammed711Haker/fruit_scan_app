(function () {
  let tfliteModel = null;
  const WASM_PATH =
    'https://cdn.jsdelivr.net/npm/@tensorflow/tfjs-tflite@0.0.1-alpha.8/dist/';

  function getTfliteApi() {
    if (typeof tflite !== 'undefined') return tflite;
    if (typeof tf !== 'undefined' && tf.tflite) return tf.tflite;
    throw new Error('TensorFlow.js TFLite library is not loaded.');
  }

  async function ensureTfliteRuntime() {
    const tfliteApi = getTfliteApi();
    await tf.ready();
    tfliteApi.setWasmPath(WASM_PATH);
    if (typeof tfliteApi.init === 'function') {
      await tfliteApi.init();
    }
    return tfliteApi;
  }

  async function loadModelFromUrl(modelUrl) {
    const tfliteApi = await ensureTfliteRuntime();
    const absoluteUrl = new URL(modelUrl, window.location.href).href;
    const response = await fetch(absoluteUrl);
    if (!response.ok) {
      throw new Error('Model file not found: ' + absoluteUrl);
    }

    const buffer = await response.arrayBuffer();
    const blob = new Blob([buffer], { type: 'application/octet-stream' });
    const blobUrl = URL.createObjectURL(blob);

    try {
      tfliteModel = await tfliteApi.loadTFLiteModel(blobUrl);
    } finally {
      URL.revokeObjectURL(blobUrl);
    }
  }

  window.fruitScanLoadModel = async function (modelUrl) {
    try {
      await loadModelFromUrl(modelUrl);
      return { ok: true };
    } catch (error) {
      console.error('FruitScan model load failed:', error);
      return { ok: false, message: String(error) };
    }
  };

  window.fruitScanPredict = async function (imageBase64) {
    if (!tfliteModel) {
      throw new Error('FruitScan model is not loaded yet.');
    }

    return new Promise((resolve, reject) => {
      const img = new Image();
      img.onload = async () => {
        try {
          const tensor = tf.tidy(() => {
            return tf.browser
              .fromPixels(img)
              .resizeBilinear([224, 224])
              .toFloat()
              .div(255.0)
              .expandDims(0);
          });

          const output = tfliteModel.predict(tensor);
          const data = await output.data();

          let bestIdx = 0;
          let best = 0;
          for (let i = 0; i < data.length; i++) {
            if (data[i] > best) {
              best = data[i];
              bestIdx = i;
            }
          }

          tensor.dispose();
          output.dispose();
          resolve({ index: bestIdx, confidence: best });
        } catch (error) {
          reject(error);
        }
      };
      img.onerror = () => reject(new Error('Failed to decode image.'));
      img.src = 'data:image/jpeg;base64,' + imageBase64;
    });
  };
})();
