#!/usr/bin/env python3
"""
Toprak sınıflandırma modelini TFLite formatına dönüştürme scripti.
Bu scripti Google Colab'da çalıştırın (model orada eğitildi).

Kullanım:
1. Colab'da bu scripti çalıştırın
2. Oluşan .tflite dosyasını indirin
3. agriscanner/assets/ klasörüne kopyalayın
"""

import tensorflow as tf
import numpy as np

# ========================================
# 1. TOPRAK SINIFLANDIRMA MODELİ (MobileNetV3)
# ========================================

# Eğitilmiş modeli yükle
MODEL_PATH = "/content/run_soil/best_soil.keras"  # Colab'daki yol
model_soil = tf.keras.models.load_model(MODEL_PATH)

# Sınıf isimleri (model çıktı sırası)
CLASS_NAMES = ['Alluvial Soil', 'Black Soil', 'Clay Soil', 'Red Soil']
print("Soil classes:", CLASS_NAMES)

# TFLite'a dönüştür
converter = tf.lite.TFLiteConverter.from_keras_model(model_soil)

# Optimizasyonlar (model boyutunu küçültmek için)
converter.optimizations = [tf.lite.Optimize.DEFAULT]

# Float16 quantization (isteğe bağlı - daha küçük model)
# converter.target_spec.supported_types = [tf.float16]

# Dönüştür
tflite_model = converter.convert()

# Kaydet
TFLITE_PATH = "/content/soil_classifier.tflite"
with open(TFLITE_PATH, "wb") as f:
    f.write(tflite_model)

print(f"TFLite model saved: {TFLITE_PATH}")
print(f"Model size: {len(tflite_model) / 1024 / 1024:.2f} MB")

# ========================================
# 2. TEST - TFLite modeli doğru çalışıyor mu?
# ========================================

# TFLite interpreter yükle
interpreter = tf.lite.Interpreter(model_path=TFLITE_PATH)
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print("\nInput details:", input_details)
print("Output details:", output_details)

# Test için rastgele görüntü
test_input = np.random.rand(1, 256, 256, 3).astype(np.float32)
interpreter.set_tensor(input_details[0]['index'], test_input)
interpreter.invoke()
output = interpreter.get_tensor(output_details[0]['index'])

print("\nTest output shape:", output.shape)
print("Test output (probabilities):", output[0])
print("Predicted class:", CLASS_NAMES[np.argmax(output[0])])

# ========================================
# 3. LABELS dosyası oluştur
# ========================================

LABELS_PATH = "/content/soil_labels.txt"
with open(LABELS_PATH, "w") as f:
    for label in CLASS_NAMES:
        f.write(label + "\n")

print(f"\nLabels saved: {LABELS_PATH}")

print("\n" + "="*50)
print("SONRAKI ADIMLAR:")
print("="*50)
print("1. soil_classifier.tflite dosyasını indirin")
print("2. soil_labels.txt dosyasını indirin")
print("3. Her iki dosyayı da agriscanner/assets/ klasörüne kopyalayın")
print("4. pubspec.yaml'da assets tanımlayın")
