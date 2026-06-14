# Plant Model Training (Bitki Modeli Eğitimi) Rehberi

Bu klasör, Agriscanner projesi içindeki **Bitki Sınıflandırma ve Hastalık Tespiti (Plant Classification)** modelini baştan ve en doğru şekilde (TensorFlow & MobileNetV2 ile) eğitmeniz için gereken tüm altyapıyı içerir.

## 1. Bu Klasörün Amacı Nedir?
Amacımız; elma, mısır, yaban mersini, kiraz gibi bitkilerin hastalıklarını ve sağlıklı hallerini tanıyan, üstelik "bitki olmayan" görüntüleri (duvar, masa vb.) "Not_Plant" sınıfı altında filtreleyen dayanıklı bir yapay zeka modeli üretmek ve bunu Flutter uygulamasına uygun `.tflite` formatına çevirmektir.

## 2. Dataset (Veri Seti) Klasörleri Nereye Konmalı?
İndirdiğiniz veya toparladığınız bitki fotoğraflarını aşağıdaki gibi `dataset_raw/original/` içine koymalısınız. Klasör isimleri **kesinlikle** `labels.txt` dosyasındaki isimlerle birebir aynı olmalıdır.

```
plant_model_training/
  dataset_raw/
    original/
      Apple___Apple_scab/
      Apple___Black_rot/
      Apple___Cedar_apple_rust/
      Apple___healthy/
      Blueberry___healthy/
      Cherry_(including_sour)___Powdery_mildew/
      Cherry_(including_sour)___healthy/
      Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot/
      Corn_(maize)___Common_rust_/
      Corn_(maize)___Northern_Leaf_Blight/
      Corn_(maize)___healthy/
```

## 3. "Not Plant" Sınıfına Nasıl Görseller Konmalı?
Modelin insan, duvar, araba, masa, halı gibi şeylere saçma sapan bitki ve hastalık demesini engellemek için `dataset_raw/not_plant/` klasörü oluşturulmuş ve `labels.txt` içerisine 12. sınıf olarak `Not_Plant` eklenmiştir.
Topladığınız rastgele fotoğrafları (odalar, sokaklar, gökyüzü vs.) `dataset_raw/not_plant/` klasörü içerisine doldurun (ideali diğer sınıfların ortalama fotoğraf sayısı kadar olmasıdır).

## 4. Eğitim Akışı ve Komutlar

Python ortamınızda (`venv` veya `conda`) öncelikle gereksinimleri kurun:
```bash
pip install -r requirements.txt
```

### Adım 1: Dataset Hazırlama
Tüm resimleri standart 224x224 boyutuna getirir ve `%80 Train`, `%10 Val`, `%10 Test` olarak ayırır.
```bash
python scripts/prepare_dataset.py
```

### Adım 2: Model Eğitimi
MobileNetV2 mimarisi ile veri setini eğitir. Ağırlıkları `outputs/saved_model/` altına kaydeder ve `outputs/plots/` altına eğitim grafiklerini çizer.
```bash
python scripts/train_plant_model.py
```

### Adım 3: Model Değerlendirmesi
Eğitilen modelin görmediği test verisi üzerindeki başarımını ölçer. Karışıklık Matrisi (Confusion Matrix) çizerek hangi bitkileri veya hastalıkları karıştırdığını raporlar (`outputs/reports/`).
```bash
python scripts/evaluate_model.py
```

### Adım 4: TFLite Çevirimi ve Optimizasyon
Modeli mobil (Flutter) için hafifleştirip `model.tflite` formatına çevirir (`outputs/tflite/` klasörüne kaydeder).
```bash
python scripts/convert_to_tflite.py
```

## 5. Flutter'a Dosyaları Taşıma
Eğitim bittikten sonra Flutter uygulamasında kullanmak için:
1. `outputs/tflite/model.tflite` dosyasını Flutter projenizdeki `assets/models/model.tflite` ile değiştirin.
2. Bu klasördeki güncel `labels.txt` dosyasını `assets/models/labels.txt` ile değiştirin.

Flutter tarafında model sonuçlarını filtrelemek için TFLite servisi içinde bir *confidence threshold (güven eşiği)*, örneğin `%70 (0.70)`, kullanılması modelin rastgele tahmin yapmasını engelleyecektir.
