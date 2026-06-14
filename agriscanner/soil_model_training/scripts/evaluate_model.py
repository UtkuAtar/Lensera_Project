import os
import json
import numpy as np
import matplotlib.pyplot as plt
from pathlib import Path
import tensorflow as tf
from tensorflow.keras.models import load_model
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score, precision_recall_fscore_support
import seaborn as sns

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

def plot_confusion_matrix(cm, classes, save_path):
    plt.figure(figsize=(10, 8))
    sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=classes, yticklabels=classes)
    plt.title('Confusion Matrix')
    plt.ylabel('True Label')
    plt.xlabel('Predicted Label')
    plt.tight_layout()
    plt.savefig(save_path)
    plt.close()

def main():
    base_dir = Path(__file__).resolve().parent.parent
    test_dir = base_dir / 'dataset_prepared' / 'test'
    model_path = base_dir / 'outputs' / 'saved_model' / 'soil_model.keras'
    
    report_dir = base_dir / 'outputs' / 'reports'
    plot_dir = base_dir / 'outputs' / 'plots'
    report_dir.mkdir(parents=True, exist_ok=True)
    plot_dir.mkdir(parents=True, exist_ok=True)

    if not model_path.exists():
        print(f"HATA: Model bulunamadi: {model_path}")
        return

    print("Model yukleniyor...")
    model = load_model(str(model_path))

    test_ds = tf.keras.utils.image_dataset_from_directory(
        test_dir,
        labels="inferred",
        label_mode="categorical",
        class_names=LABELS,
        image_size=IMG_SIZE,
        batch_size=BATCH_SIZE,
        shuffle=False
    )

    print("Test verisi degerlendiriliyor...")
    predictions = model.predict(test_ds)
    y_pred = np.argmax(predictions, axis=1)
    
    # Gercek etiketleri cikar
    y_true = []
    for images, labels in test_ds.unbatch():
        y_true.append(np.argmax(labels.numpy()))
    y_true = np.array(y_true)

    # Metrikler
    acc = accuracy_score(y_true, y_pred)
    precision, recall, f1, _ = precision_recall_fscore_support(y_true, y_pred, average='weighted', zero_division=0)
    
    metrics = {
        "accuracy": float(acc),
        "precision": float(precision),
        "recall": float(recall),
        "f1_score": float(f1)
    }

    metrics_path = report_dir / 'metrics.json'
    with open(metrics_path, 'w') as f:
        json.dump(metrics, f, indent=4)
        
    print(f"\nGenel Test Accuracy: {acc:.4f}")
    
    # Classification Report
    report = classification_report(y_true, y_pred, target_names=LABELS, zero_division=0)
    report_txt_path = report_dir / 'classification_report.txt'
    with open(report_txt_path, 'w') as f:
        f.write(report)
        
    print(f"Classification Report kaydedildi: {report_txt_path}")

    # Confusion Matrix
    cm = confusion_matrix(y_true, y_pred)
    cm_path = plot_dir / 'confusion_matrix.png'
    plot_confusion_matrix(cm, LABELS, cm_path)
    print(f"Confusion Matrix kaydedildi: {cm_path}")

if __name__ == '__main__':
    main()
