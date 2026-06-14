import os
import numpy as np
import tensorflow as tf
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from sklearn.metrics import classification_report, confusion_matrix
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

def load_labels(labels_path):
    with open(labels_path, 'r', encoding='utf-8') as f:
        return [line.strip() for line in f if line.strip()]

def main():
    base_dir = Path(__file__).resolve().parent.parent
    prep_dir = base_dir / 'dataset_prepared'
    outputs_dir = base_dir / 'outputs'
    labels_file = base_dir / 'labels.txt'
    
    test_dir = prep_dir / 'test'
    model_path = outputs_dir / 'saved_model' / 'best_plant_model.h5'
    
    if not test_dir.exists():
        print("HATA: Test klasoru bulunamadi!")
        return
        
    if not model_path.exists():
        print("HATA: Egitilmis model bulunamadi!")
        return
        
    labels = load_labels(labels_file)
    
    print("Model yukleniyor...")
    model = tf.keras.models.load_model(str(model_path))
    
    # Test generator (shuffle=False onemsiz siralama icin)
    test_datagen = ImageDataGenerator(rescale=1./255)
    test_generator = test_datagen.flow_from_directory(
        test_dir,
        target_size=(224, 224),
        batch_size=32,
        class_mode='categorical',
        classes=labels,
        shuffle=False
    )
    
    print("\nTest seti uzerinde degerlendirme basliyor...")
    # Tahminleri al
    predictions = model.predict(test_generator, verbose=1)
    y_pred = np.argmax(predictions, axis=1)
    y_true = test_generator.classes
    
    # Sonuclari Raporla
    report = classification_report(y_true, y_pred, target_names=labels)
    report_file = outputs_dir / 'reports' / 'classification_report.txt'
    
    with open(report_file, 'w', encoding='utf-8') as f:
        f.write("Bitki Modeli Test Raporu\n")
        f.write("="*50 + "\n\n")
        f.write(report)
        
    print("\nSiniflandirma Raporu:")
    print(report)
    
    # Confusion Matrix
    cm = confusion_matrix(y_true, y_pred)
    plt.figure(figsize=(12, 10))
    sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=labels, yticklabels=labels)
    plt.title('Confusion Matrix')
    plt.ylabel('Gercek Degerler')
    plt.xlabel('Tahmin Edilen Degerler')
    plt.xticks(rotation=90)
    plt.tight_layout()
    plt.savefig(outputs_dir / 'plots' / 'confusion_matrix.png')
    plt.close()
    
    print(f"\nRaporlar ve grafikler {outputs_dir} altina kaydedildi.")

if __name__ == '__main__':
    main()
