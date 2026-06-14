# Soil Model Training Pipeline

## 1. Bu klasörün amacı nedir?
Bu klasör, Agriscanner uygulamasının toprak sınıflandırma modelini (soil_model) sıfırdan ve doğru bir yapıyla eğitmek için oluşturulmuştur. Model, MobileNetV2 altyapısını kullanarak toprak çeşitlerini tanıyacak ve aynı zamanda toprak olmayan (duvar, masa, halı vb.) nesneleri reddetmesi için `Not Soil` etiketini öğrenecektir.

## 2. Dataset klasörleri nereye konmalı?
Comprehensive Soil Classification Dataset'inden indirdiğin verileri şu şekilde klasörlere yerleştirmelisin:
- Orijinal toprak görselleri: `dataset_raw/original/` içine.
- Veri artırımı (GAN vb.) ile üretilen sentetik görseller (varsa): `dataset_raw/cyaug/` içine.

*Önemli: `original/` ve `cyaug/` içinde direkt sınıfların klasörleri bulunmalıdır (Örn: `dataset_raw/original/Alluvial Soil/resim.jpg`)*

## 3. Not Soil klasörüne nasıl görseller konmalı?
Uygulamanın toprağı duvarla, asfaltla veya elinle karıştırmasını engellemek için `dataset_raw/not_soil/` klasörünün içine bu tür "toprak olmayan" (Not Soil) karışık görseller koymalısın. Bu klasörün içinde alt klasör olmasına gerek yoktur, görselleri direkt `dataset_raw/not_soil/` içine atabilirsin.

## 4. Dataset nasıl hazırlanır?
Tüm raw verileri klasörlere attıktan sonra şu komutu çalıştır:
```bash
python scripts/prepare_dataset.py
```
Bu script verileri karıştırıp Train (%70), Validation (%15) ve Test (%15) olarak `dataset_prepared/` altına bölecektir. Sentetik görseller sadece Train setine dahil edilecektir.

## 5. Model nasıl eğitilir?
Veriler hazırlandıktan sonra eğitimi başlatmak için:
```bash
python scripts/train_soil_model.py
```
Bu script, MobileNetV2 ile transfer learning yapacak, en iyi modeli kaydedecek ve eğitim grafiklerini `outputs/plots/` altına çıkartacaktır.

## 6. Model nasıl test edilir?
Modelin başarısını görmek için:
```bash
python scripts/evaluate_model.py
```
Bu komut, test seti üzerinde çalışarak Accuracy, F1-Score hesaplayacak, detaylı bir metrik raporu ve karmaşıklık matrisi (confusion matrix) oluşturacaktır.

## 7. TFLite model nasıl oluşturulur?
Flutter tarafında kullanmak üzere modeli `.tflite` formatına çevirmek için:
```bash
python scripts/convert_to_tflite.py
```

## 8. Flutter’a hangi dosyalar taşınmalı?
Eğitim tamamlandığında `outputs/tflite/` klasöründeki şu iki dosyayı uygulamanın `assets/models/` klasörüne kopyalamalısın:
- `soil_model.tflite`
- `soil_labels.txt`

## 9. Flutter Tarafında Confidence Threshold
TFLite dosyalarını projeye taşıdıktan sonra, Flutter kodlarında mutlaka **Confidence Threshold (Güven Eşiği)** uygulanmalıdır. Örn: `%65` gibi bir eşik koyularak, `Not Soil` sınıfı tespit edildiğinde veya eşiğin altı sonuçlarda "Toprak Tanınamadı" uyarısı çıkartılmalıdır.
