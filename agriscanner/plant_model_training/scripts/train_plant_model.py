import os
import tensorflow as tf
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.layers import Dense, GlobalAveragePooling2D, Dropout
from tensorflow.keras.models import Model
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.callbacks import ModelCheckpoint, EarlyStopping, ReduceLROnPlateau
import matplotlib.pyplot as plt
from pathlib import Path

def load_labels(labels_path):
    with open(labels_path, 'r', encoding='utf-8') as f:
        return [line.strip() for line in f if line.strip()]

def main():
    base_dir = Path(__file__).resolve().parent.parent
    prep_dir = base_dir / 'dataset_prepared'
    outputs_dir = base_dir / 'outputs'
    labels_file = base_dir / 'labels.txt'
    
    train_dir = prep_dir / 'train'
    val_dir = prep_dir / 'val'
    
    if not train_dir.exists() or not val_dir.exists():
        print("HATA: Hazirlanmis dataset bulunamadi! Once prepare_dataset.py calistirin.")
        return
        
    labels = load_labels(labels_file)
    num_classes = len(labels)
    
    # Egitim Parametreleri
    IMG_SIZE = (224, 224)
    BATCH_SIZE = 32
    EPOCHS = 30
    
    print(f"Egitim basliyor... Toplam sinif sayisi: {num_classes}")
    
    # Data Generators (Data Augmentation sadece train icin)
    train_datagen = ImageDataGenerator(
        rescale=1./255,
        rotation_range=30,
        width_shift_range=0.2,
        height_shift_range=0.2,
        shear_range=0.2,
        zoom_range=0.2,
        horizontal_flip=True,
        fill_mode='nearest'
    )
    
    val_datagen = ImageDataGenerator(rescale=1./255)
    
    train_generator = train_datagen.flow_from_directory(
        train_dir,
        target_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        classes=labels,
        shuffle=True
    )
    
    val_generator = val_datagen.flow_from_directory(
        val_dir,
        target_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        class_mode='categorical',
        classes=labels,
        shuffle=False
    )
    
    # Model Mimarisi (MobileNetV2 Transfer Learning)
    base_model = MobileNetV2(
        weights='imagenet',
        include_top=False,
        input_shape=(224, 224, 3)
    )
    
    base_model.trainable = False # Feature extraction icin dondur
    
    x = base_model.output
    x = GlobalAveragePooling2D()(x)
    x = Dropout(0.3)(x)
    x = Dense(128, activation='relu')(x)
    x = Dropout(0.3)(x)
    predictions = Dense(num_classes, activation='softmax')(x)
    
    model = Model(inputs=base_model.input, outputs=predictions)
    
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
        loss='categorical_crossentropy',
        metrics=['accuracy']
    )
    
    # Callbacks
    model_path = str(outputs_dir / 'saved_model' / 'best_plant_model.h5')
    checkpoint = ModelCheckpoint(model_path, monitor='val_accuracy', save_best_only=True, mode='max', verbose=1)
    early_stop = EarlyStopping(monitor='val_accuracy', patience=5, restore_best_weights=True, verbose=1)
    reduce_lr = ReduceLROnPlateau(monitor='val_loss', factor=0.2, patience=3, min_lr=1e-5, verbose=1)
    
    # Egitim
    history = model.fit(
        train_generator,
        epochs=EPOCHS,
        validation_data=val_generator,
        callbacks=[checkpoint, early_stop, reduce_lr]
    )
    
    # Sonuclari Ciz ve Kaydet
    plot_dir = outputs_dir / 'plots'
    
    # Accuracy Plot
    plt.figure(figsize=(10,6))
    plt.plot(history.history['accuracy'], label='Train Accuracy')
    plt.plot(history.history['val_accuracy'], label='Validation Accuracy')
    plt.title('Model Accuracy')
    plt.ylabel('Accuracy')
    plt.xlabel('Epoch')
    plt.legend()
    plt.savefig(plot_dir / 'accuracy_plot.png')
    plt.close()
    
    # Loss Plot
    plt.figure(figsize=(10,6))
    plt.plot(history.history['loss'], label='Train Loss')
    plt.plot(history.history['val_loss'], label='Validation Loss')
    plt.title('Model Loss')
    plt.ylabel('Loss')
    plt.xlabel('Epoch')
    plt.legend()
    plt.savefig(plot_dir / 'loss_plot.png')
    plt.close()
    
    print(f"\nEgitim tamamlandi. En iyi model kaydedildi: {model_path}")
    print(f"Grafikler kaydedildi: {plot_dir}")

if __name__ == '__main__':
    main()
