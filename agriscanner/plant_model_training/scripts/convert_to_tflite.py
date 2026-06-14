import tensorflow as tf
from pathlib import Path

def main():
    base_dir = Path(__file__).resolve().parent.parent
    saved_model_path = base_dir / 'outputs' / 'saved_model' / 'best_plant_model.h5'
    tflite_dir = base_dir / 'outputs' / 'tflite'
    
    if not saved_model_path.exists():
        print("HATA: Egitilmis h5 modeli bulunamadi!")
        return
        
    tflite_dir.mkdir(parents=True, exist_ok=True)
    
    print("Model TensorFlow Lite formatina cevriliyor...")
    
    # Modeli yukle
    model = tf.keras.models.load_model(str(saved_model_path))
    
    # Converter olustur
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    
    # Optimizasyon (mobil cihazlar icin)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    
    # Cevir
    tflite_model = converter.convert()
    
    # Kaydet
    output_path = tflite_dir / 'model.tflite'
    with open(output_path, 'wb') as f:
        f.write(tflite_model)
        
    print(f"\nBasariyla cevrildi ve kaydedildi: {output_path}")
    print("\nLutfen bu modeli Flutter uygulamanizin assets/models/ klasorune kopyalayin.")

if __name__ == '__main__':
    main()
