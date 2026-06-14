"""
Adım 4: Keras modelini TFLite'a çevir
Float16 quantization ile boyut küçültme
"""
import tensorflow as tf
import os
import numpy as np

MODEL_PATH = "../outputs/final_model.keras"
OUTPUT_PATH = "../outputs/model.tflite"

if not os.path.exists(MODEL_PATH):
    print(f"❌ Model bulunamadı: {MODEL_PATH}")
    print("Önce 03_train_model.py'yi çalıştır!")
    exit(1)

print("Model yükleniyor...")
model = tf.keras.models.load_model(MODEL_PATH)

# Model bilgileri
print(f"Input shape:  {model.input_shape}")
print(f"Output shape: {model.output_shape}")
print(f"Parametre:    {model.count_params():,}")

# ─── TFLite Çevirme ───
print("\nTFLite'a çevriliyor...")
converter = tf.lite.TFLiteConverter.from_keras_model(model)

# Float16 quantization (boyut ~yarıya düşer, hız kaybı minimal)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]

tflite_model = converter.convert()

with open(OUTPUT_PATH, "wb") as f:
    f.write(tflite_model)

size_mb = os.path.getsize(OUTPUT_PATH) / (1024 * 1024)
print(f"\n✅ TFLite model kaydedildi: {OUTPUT_PATH}")
print(f"   Boyut: {size_mb:.1f} MB")

# ─── Doğrulama ───
print("\nDoğrulama yapılıyor...")
interpreter = tf.lite.Interpreter(model_path=OUTPUT_PATH)
interpreter.allocate_tensors()

inp = interpreter.get_input_details()[0]
out = interpreter.get_output_details()[0]

print(f"  TFLite Input:  {inp['shape']} ({inp['dtype']})")
print(f"  TFLite Output: {out['shape']} ({out['dtype']})")

# Random noise testi
dummy = np.random.rand(*inp['shape']).astype(np.float32)
interpreter.set_tensor(inp['index'], dummy)
interpreter.invoke()
result = interpreter.get_tensor(out['index'])[0]

print(f"  Random noise max confidence: {result.max()*100:.1f}%")
if result.max() < 0.3:
    print("  ✅ Model gürültüde emin değil — iyi!")
elif result.max() < 0.5:
    print("  ⚠️ Hafif bias var ama kabul edilebilir")
else:
    print("  ❌ Yüksek bias! Modelde sorun olabilir")

print(f"\n{'='*50}")
print("Şimdi yapman gereken:")
print(f"  cp {OUTPUT_PATH} ~/Desktop/Bitirme/agriscanner/assets/models/model.tflite")
print(f"  cp ../outputs/labels.txt ~/Desktop/Bitirme/agriscanner/assets/models/labels.txt")
