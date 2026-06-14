import os
import matplotlib.pyplot as plt
from pathlib import Path
import tensorflow as tf
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras import layers, models
from tensorflow.keras.callbacks import EarlyStopping, ModelCheckpoint
from sklearn.utils.class_weight import compute_class_weight
import numpy as np

import ssl
ssl._create_default_https_context = ssl._create_unverified_context


# Kesin sınıf sırası (Alfabetik siralamayi engeller)
LABELS = [
    "Alluvial Soil",
    "Black Soil",
    "Laterite Soil",
    "Red Soil",
    "Yellow Soil",
    "Arid Soil",
    "Mountain Soil",
    "Not Soil"
]

IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS = 30
INITIAL_LR = 0.0001
NUM_CLASSES = 8

def plot_history(history, save_path):
    acc = history.history.get('accuracy', [])
    val_acc = history.history.get('val_accuracy', [])
    loss = history.history.get('loss', [])
    val_loss = history.history.get('val_loss', [])

    plt.figure(figsize=(12, 4))
    
    plt.subplot(1, 2, 1)
    plt.plot(acc, label='Training Accuracy')
    plt.plot(val_acc, label='Validation Accuracy')
    plt.title('Training and Validation Accuracy')
    plt.legend()

    plt.subplot(1, 2, 2)
    plt.plot(loss, label='Training Loss')
    plt.plot(val_loss, label='Validation Loss')
    plt.title('Training and Validation Loss')
    plt.legend()

    plt.savefig(save_path)
    plt.close()

def main():
    base_dir = Path(__file__).resolve().parent.parent
    train_dir = base_dir / 'dataset_prepared' / 'train'
    val_dir = base_dir / 'dataset_prepared' / 'val'
    output_model_path = base_dir / 'outputs' / 'saved_model' / 'soil_model.keras'
    output_plot_path = base_dir / 'outputs' / 'plots' / 'training_history.png'
    
    # Dataset yukleme - kesin class_names ile
    train_ds = tf.keras.utils.image_dataset_from_directory(
        train_dir,
        labels="inferred",
        label_mode="categorical",
        class_names=LABELS,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        shuffle=True
    )

    val_ds = tf.keras.utils.image_dataset_from_directory(
        val_dir,
        labels="inferred",
        label_mode="categorical",
        class_names=LABELS,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        shuffle=False
    )

    # Class weights hesaplama
    print("Class weights hesaplaniyor...")
    y_train = []
    for images, labels in train_ds.unbatch():
        y_train.append(np.argmax(labels.numpy()))
    
    classes = np.unique(y_train)
    weights = compute_class_weight(class_weight='balanced', classes=classes, y=y_train)
    class_weights = dict(zip(classes, weights))
    print("Class Weights:", class_weights)

    # Prefeching for performance
    AUTOTUNE = tf.data.AUTOTUNE
    train_ds = train_ds.prefetch(buffer_size=AUTOTUNE)
    val_ds = val_ds.prefetch(buffer_size=AUTOTUNE)

    # Data Augmentation & Preprocessing
    data_augmentation = tf.keras.Sequential([
        layers.RandomFlip("horizontal"),
        layers.RandomRotation(0.2),
        layers.RandomZoom(0.2),
        layers.RandomBrightness(0.2),
    ])

    preprocess_input = tf.keras.applications.mobilenet_v2.preprocess_input

    # Base Model (MobileNetV2)
    base_model = MobileNetV2(input_shape=(224, 224, 3), include_top=False, weights='imagenet')
    base_model.trainable = False

    # Model definition
    inputs = tf.keras.Input(shape=(224, 224, 3))
    x = data_augmentation(inputs)
    x = preprocess_input(x)
    x = base_model(x, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(NUM_CLASSES, activation='softmax')(x)

    model = models.Model(inputs, outputs)

    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=INITIAL_LR),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )

    callbacks = [
        EarlyStopping(monitor='val_loss', patience=5, restore_best_weights=True),
        ModelCheckpoint(filepath=str(output_model_path), monitor='val_accuracy', save_best_only=True)
    ]

    print("Egitim basliyor...")
    history = model.fit(
        train_ds,
        epochs=EPOCHS,
        validation_data=val_ds,
        class_weight=class_weights,
        callbacks=callbacks
    )

    print("\nEgitim tamamlandi. Grafik kaydediliyor...")
    output_plot_path.parent.mkdir(parents=True, exist_ok=True)
    plot_history(history, output_plot_path)
    
    val_loss, val_acc = model.evaluate(val_ds)
    print(f"\nFinal Validation Accuracy: {val_acc:.4f}")
    print(f"Final Validation Loss: {val_loss:.4f}")

if __name__ == '__main__':
    main()
