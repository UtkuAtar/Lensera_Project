# 🌱 TFLite Model Oluşturma Rehberi (Google Colab)

Bu rehber, toprak sınıflandırma modelinizi TensorFlow Lite formatına dönüştürmenizi adım adım anlatır.

---

## 📋 Adım 1: Google Colab'ı Açın

1. Tarayıcınızda şu adrese gidin: https://colab.research.google.com
2. Google hesabınızla giriş yapın
3. Sol üstten **"Dosya" > "Yeni not defteri"** seçin

---

## 📋 Adım 2: Kaggle API Anahtarınızı Yükleyin

Colab'da yeni bir hücre oluşturun ve şu kodu çalıştırın:

```python
# Kaggle API anahtarı yükle (kaggle.json dosyanız olmalı)
from google.colab import files
uploaded = files.upload()  # kaggle.json dosyasını seçin

import os
os.makedirs("/root/.kaggle", exist_ok=True)
!cp kaggle.json /root/.kaggle/kaggle.json
!chmod 600 /root/.kaggle/kaggle.json
print("✅ Kaggle bağlantısı hazır!")
```

> **Not:** kaggle.json dosyanızı https://www.kaggle.com/settings adresinden "Create New API Token" butonuna tıklayarak indirebilirsiniz.

---

## 📋 Adım 3: Veri Setini İndirin

Yeni bir hücrede:

```python
# Toprak görüntüleri veri setini indir
!mkdir -p /content/data/soil_images
!kaggle datasets download -d faisalkhaan/soil-image-classification -p /content/data/soil_images --unzip
print("✅ Veri seti indirildi!")

# Klasör yapısını kontrol et
!ls -la /content/data/soil_images
```

---

## 📋 Adım 4: Veri Setini Hazırlayın

```python
import os
from pathlib import Path

SOIL_ROOT = Path("/content/data/soil_images")

# Train ve Test klasörlerini bul
train_dirs = [p for p in SOIL_ROOT.rglob("*")
              if p.is_dir() and p.name.lower() in ["train", "train_data", "training"]]
test_dirs = [p for p in SOIL_ROOT.rglob("*")
             if p.is_dir() and p.name.lower() in ["test", "test_data", "testing"]]

TRAIN_DIR = str(train_dirs[0])
TEST_DIR = str(test_dirs[0])

print("TRAIN_DIR:", TRAIN_DIR)
print("TEST_DIR:", TEST_DIR)
print("Train classes:", os.listdir(TRAIN_DIR))
```

---

## 📋 Adım 5: Modeli Eğitin

```python
import tensorflow as tf
from tensorflow.keras import layers
from tensorflow.keras.applications import MobileNetV3Small
import numpy as np

# Ayarlar
IMG_SIZE = (256, 256)
BATCH_SIZE = 32
SEED = 42

# Dataset oluştur
train_ds = tf.keras.utils.image_dataset_from_directory(
    TRAIN_DIR,
    validation_split=0.2,
    subset="training",
    seed=SEED,
    image_size=IMG_SIZE,
    batch_size=BATCH_SIZE,
    shuffle=True
)

val_ds = tf.keras.utils.image_dataset_from_directory(
    TRAIN_DIR,
    validation_split=0.2,
    subset="validation",
    seed=SEED,
    image_size=IMG_SIZE,
    batch_size=BATCH_SIZE
)

class_names = train_ds.class_names
NUM_CLASSES = len(class_names)
print("📊 Sınıflar:", class_names)

# Cache ve prefetch
AUTOTUNE = tf.data.AUTOTUNE
train_ds = train_ds.cache().prefetch(AUTOTUNE)
val_ds = val_ds.cache().prefetch(AUTOTUNE)

# Model oluştur
data_aug = tf.keras.Sequential([
    layers.RandomFlip("horizontal"),
    layers.RandomRotation(0.05),
    layers.RandomZoom(0.08),
    layers.RandomContrast(0.08),
])

normalizer = layers.Rescaling(1./255)

base = MobileNetV3Small(
    input_shape=(256, 256, 3),
    include_top=False,
    weights="imagenet"
)
base.trainable = False

inp = tf.keras.Input((256, 256, 3))
x = data_aug(inp)
x = normalizer(x)
x = base(x, training=False)
x = layers.GlobalAveragePooling2D()(x)
x = layers.Dropout(0.30)(x)
out = layers.Dense(NUM_CLASSES, activation="softmax")(x)

model = tf.keras.Model(inp, out)
model.summary()

# Compile
model.compile(
    optimizer=tf.keras.optimizers.Adam(1e-3),
    loss="sparse_categorical_crossentropy",
    metrics=["accuracy"]
)

# Callbacks
os.makedirs("/content/checkpoints", exist_ok=True)

callbacks = [
    tf.keras.callbacks.ModelCheckpoint(
        "/content/checkpoints/best_soil.keras",
        monitor="val_accuracy",
        save_best_only=True,
        verbose=1
    ),
    tf.keras.callbacks.EarlyStopping(
        monitor="val_accuracy",
        patience=6,
        restore_best_weights=True
    ),
    tf.keras.callbacks.ReduceLROnPlateau(
        monitor="val_loss",
        factor=0.5,
        patience=2,
        verbose=1
    ),
]

# Eğitim
print("🚀 Eğitim başlıyor...")
history = model.fit(
    train_ds,
    validation_data=val_ds,
    epochs=20,
    callbacks=callbacks
)

print("✅ Eğitim tamamlandı!")
```

---

## 📋 Adım 6: Modeli TFLite'a Dönüştürün

```python
# En iyi modeli yükle
model = tf.keras.models.load_model("/content/checkpoints/best_soil.keras")

# TFLite'a dönüştür
converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]

tflite_model = converter.convert()

# Kaydet
with open("/content/soil_classifier.tflite", "wb") as f:
    f.write(tflite_model)

print(f"✅ TFLite model kaydedildi!")
print(f"📦 Model boyutu: {len(tflite_model) / 1024 / 1024:.2f} MB")

# Labels dosyası oluştur
with open("/content/soil_labels.txt", "w") as f:
    for label in class_names:
        f.write(label + "\n")

print("✅ Labels dosyası kaydedildi!")
print("📋 Sınıflar:", class_names)
```

---

## 📋 Adım 7: Modeli Test Edin

```python
# TFLite modeli test et
interpreter = tf.lite.Interpreter(model_path="/content/soil_classifier.tflite")
interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print("Input shape:", input_details[0]['shape'])
print("Output shape:", output_details[0]['shape'])

# Test görüntüsü ile dene
import glob
test_images = glob.glob(TEST_DIR + "/**/*.jpg", recursive=True)
if test_images:
    test_img = tf.keras.utils.load_img(test_images[0], target_size=(256, 256))
    test_array = tf.keras.utils.img_to_array(test_img)
    test_array = np.expand_dims(test_array, axis=0).astype(np.float32)
    
    interpreter.set_tensor(input_details[0]['index'], test_array)
    interpreter.invoke()
    output = interpreter.get_tensor(output_details[0]['index'])
    
    predicted_class = class_names[np.argmax(output[0])]
    confidence = np.max(output[0]) * 100
    
    print(f"\n🧪 Test Sonucu:")
    print(f"   Tahmin: {predicted_class}")
    print(f"   Güven: %{confidence:.1f}")
```

---

## 📋 Adım 8: Dosyaları İndirin

```python
from google.colab import files

# TFLite modelini indir
files.download("/content/soil_classifier.tflite")

# Labels dosyasını indir
files.download("/content/soil_labels.txt")

print("✅ Dosyalar indirildi!")
```

---

## 📋 Adım 9: Flutter Projesine Ekleyin

1. İndirdiğiniz `soil_classifier.tflite` dosyasını şu klasöre kopyalayın:
   ```
   agriscanner/assets/models/soil_classifier.tflite
   ```

2. `soil_labels.txt` dosyasını da aynı klasöre kopyalayın:
   ```
   agriscanner/assets/models/soil_labels.txt
   ```

3. Terminal'de çalıştırın:
   ```bash
   cd agriscanner
   flutter pub get
   flutter run
   ```

---

## ⚠️ Önemli Notlar

1. **Sınıf Sırası:** Model çıktısı şu sırada olmalı:
   - 0: Alluvial Soil
   - 1: Black Soil
   - 2: Clay Soil
   - 3: Red Soil

2. **Input Boyutu:** 256x256x3 (RGB)

3. **Model olmadan da çalışır:** Uygulama TFLite model bulamazsa otomatik olarak renk analizi yöntemini kullanır.

---

## 🆘 Sorun Giderme

**"Kaggle API key not found" hatası:**
- kaggle.json dosyanızı Colab'a yükleyin

**"Dataset not found" hatası:**
- Kaggle hesabınızda dataset'i kabul etmiş olmanız gerekebilir

**Model çok büyükse:**
- Quantization ekleyin:
```python
converter.target_spec.supported_types = [tf.float16]
```

---

Herhangi bir sorun yaşarsanız bana bildirin! 🌱
