import os
import shutil
from pathlib import Path
import tensorflow as tf

def main():
    base_dir = Path(__file__).resolve().parent.parent
    model_path = base_dir / 'outputs' / 'saved_model' / 'soil_model.keras'
    tflite_dir = base_dir / 'outputs' / 'tflite'
    tflite_model_path = tflite_dir / 'soil_model.tflite'
    
    labels_src = base_dir / 'labels.txt'
    labels_dst = tflite_dir / 'soil_labels.txt'
    
    tflite_dir.mkdir(parents=True, exist_ok=True)

    if not model_path.exists():
        print(f"HATA: Keras modeli bulunamadi: {model_path}")
        return

    print("Keras modeli yukleniyor...")
    model = tf.keras.models.load_model(str(model_path))
    
    print("\nTFLite donusumu basliyor...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    
    # Daha uyumlu olmasi ve mobilde sorunsuz calismasi icin standart donusum:
    # Eger boyutu kucultmek istersen asagidaki satirlari acabilirsin:
    # converter.optimizations = [tf.lite.Optimize.DEFAULT]
    # converter.target_spec.supported_types = [tf.float16]
    
    tflite_model = converter.convert()
    
    with open(tflite_model_path, 'wb') as f:
        f.write(tflite_model)
        
    print(f"TFLite modeli kaydedildi: {tflite_model_path}")
    
    # Etiketleri kopyala
    if labels_src.exists():
        shutil.copy(labels_src, labels_dst)
        print(f"Etiketler kopyalandi: {labels_dst}")
    else:
        print("UYARI: labels.txt bulunamadi!")

    print("\n--- FLUTTER ICI BILGILER ---")
    print("Model input shape: [1, 224, 224, 3]")
    print("Model output shape: [1, 8] (Softmax)")
    print("Onerilen Input Büyüklüğü: 224x224")
    print("Normalize Degerleri: Gorseli Float32'ye cevirip /127.5 - 1 yapilmasi onerilir (MobileNetV2 standardi).")
    print("----------------------------")

if __name__ == '__main__':
    main()
