"""
Adım 3: MobileNetV2 ile Model Eğitimi
Transfer Learning + Fine-Tuning
"""
import tensorflow as tf
from tensorflow.keras import layers, models, callbacks
import os
import json
import numpy as np

# ─── GPU kontrolü ───
print("TensorFlow version:", tf.__version__)
gpus = tf.config.list_physical_devices('GPU')
if gpus:
    print(f"GPU bulundu: {gpus}")
    for gpu in gpus:
        tf.config.experimental.set_memory_growth(gpu, True)
else:
    print("GPU bulunamadı, CPU ile eğitim yapılacak (yavaş olabilir)")

# ─── Ayarlar ───
DATASET_DIR = "../dataset"
IMG_SIZE = 224
BATCH_SIZE = 32
EPOCHS_FROZEN = 10
EPOCHS_FINETUNE = 15
OUTPUT_DIR = "../outputs"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# ─── Dataset kontrol ───
train_dir = os.path.join(DATASET_DIR, "train")
val_dir = os.path.join(DATASET_DIR, "val")

if not os.path.exists(train_dir):
    print(f"❌ Train klasörü bulunamadı: {train_dir}")
    print("Önce 02_prepare_dataset.py'yi çalıştır!")
    exit(1)

# ─── Dataset Yükleme ───
train_ds = tf.keras.utils.image_dataset_from_directory(
    train_dir,
    image_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    label_mode="categorical",
    shuffle=True,
    seed=42,
)

val_ds = tf.keras.utils.image_dataset_from_directory(
    val_dir,
    image_size=(IMG_SIZE, IMG_SIZE),
    batch_size=BATCH_SIZE,
    label_mode="categorical",
    shuffle=False,
)

class_names = train_ds.class_names
num_classes = len(class_names)
print(f"\nSınıf sayısı: {num_classes}")
for i, name in enumerate(class_names):
    print(f"  {i}: {name}")

# ─── Labels dosyasını kaydet ───
labels_path = os.path.join(OUTPUT_DIR, "labels.txt")
with open(labels_path, "w") as f:
    f.write("\n".join(class_names))
print(f"\n✅ labels.txt kaydedildi ({num_classes} sınıf)")

# ─── Class weights hesapla (dengesizlik için) ───
class_counts = []
for class_name in class_names:
    class_dir = os.path.join(train_dir, class_name)
    count = len(os.listdir(class_dir))
    class_counts.append(count)
    
total = sum(class_counts)
class_weights = {}
for i, count in enumerate(class_counts):
    class_weights[i] = total / (num_classes * count)
    
print(f"\nClass weights (dengesizlik düzeltmesi):")
for i, name in enumerate(class_names):
    print(f"  {name}: {class_weights[i]:.2f} ({class_counts[i]} görsel)")

# ─── Performance Optimization ───
AUTOTUNE = tf.data.AUTOTUNE
train_ds = train_ds.prefetch(AUTOTUNE)
val_ds = val_ds.prefetch(AUTOTUNE)

# ─── Data Augmentation ───
data_augmentation = tf.keras.Sequential([
    layers.RandomFlip("horizontal_and_vertical"),
    layers.RandomRotation(0.3),
    layers.RandomZoom(0.2),
    layers.RandomBrightness(0.2),
    layers.RandomContrast(0.2),
], name="data_augmentation")

# ─── Model: MobileNetV2 ───
base_model = tf.keras.applications.MobileNetV2(
    input_shape=(IMG_SIZE, IMG_SIZE, 3),
    include_top=False,
    weights="imagenet",
)
base_model.trainable = False  # Freeze

# Model mimarisi
inputs = layers.Input(shape=(IMG_SIZE, IMG_SIZE, 3))
x = layers.Rescaling(1.0 / 255.0)(inputs)       # 0-255 → 0-1 (Flutter ile aynı!)
x = data_augmentation(x)                          # Sadece eğitimde aktif
x = base_model(x, training=False)
x = layers.GlobalAveragePooling2D()(x)
x = layers.Dropout(0.3)(x)
x = layers.Dense(256, activation="relu")(x)
x = layers.Dropout(0.2)(x)
outputs = layers.Dense(num_classes, activation="softmax")(x)

model = models.Model(inputs, outputs)

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
    loss="categorical_crossentropy",
    metrics=["accuracy"],
)

print(f"\nModel parametreleri: {model.count_params():,}")
print(f"  Eğitilebilir: {sum(tf.keras.backend.count_params(w) for w in model.trainable_weights):,}")

# ─── Callbacks ───
cb1 = [
    callbacks.EarlyStopping(patience=5, restore_best_weights=True, monitor="val_accuracy"),
    callbacks.ReduceLROnPlateau(factor=0.5, patience=3, min_lr=1e-6, monitor="val_loss"),
    callbacks.ModelCheckpoint(
        os.path.join(OUTPUT_DIR, "best_frozen.keras"),
        save_best_only=True, monitor="val_accuracy", verbose=1
    ),
]

# ══════════════════════════════════════
# AŞAMA 1: Transfer Learning (Frozen)
# ══════════════════════════════════════
print("\n" + "="*50)
print("AŞAMA 1: Transfer Learning (Base Frozen)")
print("="*50)

history1 = model.fit(
    train_ds,
    validation_data=val_ds,
    epochs=EPOCHS_FROZEN,
    callbacks=cb1,
    class_weight=class_weights,
)

frozen_acc = max(history1.history["val_accuracy"])
print(f"\n✅ Aşama 1 tamamlandı. En iyi val accuracy: {frozen_acc*100:.1f}%")

# ══════════════════════════════════════
# AŞAMA 2: Fine-Tuning
# ══════════════════════════════════════
print("\n" + "="*50)
print("AŞAMA 2: Fine-Tuning (Son 30 katman açık)")
print("="*50)

base_model.trainable = True
for layer in base_model.layers[:-30]:
    layer.trainable = False

trainable_count = sum(tf.keras.backend.count_params(w) for w in model.trainable_weights)
print(f"Eğitilebilir parametre: {trainable_count:,}")

model.compile(
    optimizer=tf.keras.optimizers.Adam(learning_rate=1e-5),
    loss="categorical_crossentropy",
    metrics=["accuracy"],
)

cb2 = [
    callbacks.EarlyStopping(patience=5, restore_best_weights=True, monitor="val_accuracy"),
    callbacks.ReduceLROnPlateau(factor=0.5, patience=3, min_lr=1e-7, monitor="val_loss"),
    callbacks.ModelCheckpoint(
        os.path.join(OUTPUT_DIR, "best_finetuned.keras"),
        save_best_only=True, monitor="val_accuracy", verbose=1
    ),
]

history2 = model.fit(
    train_ds,
    validation_data=val_ds,
    epochs=EPOCHS_FINETUNE,
    callbacks=cb2,
    class_weight=class_weights,
)

finetune_acc = max(history2.history["val_accuracy"])
print(f"\n✅ Aşama 2 tamamlandı. En iyi val accuracy: {finetune_acc*100:.1f}%")

# ─── Final Model Kaydet ───
final_path = os.path.join(OUTPUT_DIR, "final_model.keras")
model.save(final_path)
print(f"\n✅ Final model kaydedildi: {final_path}")
print(f"   Frozen accuracy:    {frozen_acc*100:.1f}%")
print(f"   Fine-tuned accuracy: {finetune_acc*100:.1f}%")
