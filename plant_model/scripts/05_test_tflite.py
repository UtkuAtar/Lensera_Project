"""
Adım 5: TFLite modeli test et
Test set üzerinde doğruluk + confusion matrix + random noise bias testi
"""
import tensorflow as tf
import numpy as np
from PIL import Image
from pathlib import Path
from collections import defaultdict

MODEL = "../outputs/model.tflite"
LABELS = "../outputs/labels.txt"
TEST_DIR = "../dataset/test"

# ─── Kontroller ───
if not Path(MODEL).exists():
    print(f"❌ Model bulunamadı: {MODEL}")
    exit(1)
if not Path(LABELS).exists():
    print(f"❌ Labels bulunamadı: {LABELS}")
    exit(1)

with open(LABELS) as f:
    labels = [l.strip() for l in f if l.strip()]

interpreter = tf.lite.Interpreter(model_path=MODEL)
interpreter.allocate_tensors()
inp = interpreter.get_input_details()[0]
out = interpreter.get_output_details()[0]
size = inp["shape"][1]

print(f"Model: {MODEL}")
print(f"Input: {inp['shape']}, Output: {out['shape']}")
print(f"Labels: {len(labels)} sınıf")

def predict(image_path):
    img = Image.open(image_path).convert("RGB").resize((size, size))
    arr = np.array(img, dtype=np.float32) / 255.0  # Flutter ile aynı normalizasyon!
    arr = np.expand_dims(arr, 0)
    interpreter.set_tensor(inp["index"], arr)
    interpreter.invoke()
    return interpreter.get_tensor(out["index"])[0]

# ══════════════════════════════════════
# TEST 1: Random Noise Bias Kontrolü
# ══════════════════════════════════════
print("\n" + "="*50)
print("TEST 1: Random Noise Bias Kontrolü")
print("="*50)

noise_results = []
for _ in range(10):
    dummy = np.random.rand(1, size, size, 3).astype(np.float32)
    interpreter.set_tensor(inp["index"], dummy)
    interpreter.invoke()
    result = interpreter.get_tensor(out["index"])[0]
    noise_results.append(result.max())

avg_noise = np.mean(noise_results)
print(f"  Ortalama max confidence (noise): {avg_noise*100:.1f}%")
if avg_noise < 0.2:
    print("  ✅ Mükemmel! Model gürültüde emin değil.")
elif avg_noise < 0.4:
    print("  ⚠️ Kabul edilebilir ama ideal değil.")
else:
    print("  ❌ Model biased! Eğitim tekrarlanmalı.")

# ══════════════════════════════════════
# TEST 2: Test Set Doğruluk
# ══════════════════════════════════════
print("\n" + "="*50)
print("TEST 2: Test Set Doğruluk Analizi")
print("="*50)

if not Path(TEST_DIR).exists():
    print(f"  ⚠️ Test klasörü bulunamadı: {TEST_DIR}")
    print("  Önce 02_prepare_dataset.py'yi çalıştır!")
    exit(0)

correct = 0
total = 0
class_results = defaultdict(lambda: {"correct": 0, "total": 0})
confusion = defaultdict(lambda: defaultdict(int))

for class_dir in sorted(Path(TEST_DIR).iterdir()):
    if not class_dir.is_dir():
        continue
    true_label = class_dir.name
    
    images = list(class_dir.glob("*.*"))
    for img_path in images[:100]:  # Sınıf başı max 100
        try:
            result = predict(str(img_path))
            pred_idx = np.argmax(result)
            pred_label = labels[pred_idx]
            confidence = result[pred_idx]
            
            is_correct = pred_label == true_label
            if is_correct:
                correct += 1
                class_results[true_label]["correct"] += 1
            
            class_results[true_label]["total"] += 1
            confusion[true_label][pred_label] += 1
            total += 1
        except Exception as e:
            pass

# Sonuçlar
print(f"\n{'Sınıf':<50} {'Doğruluk':>10} {'Sayı':>8}")
print("-" * 70)
for name in sorted(class_results.keys()):
    c = class_results[name]["correct"]
    t = class_results[name]["total"]
    acc = c / t * 100 if t > 0 else 0
    bar = "█" * int(acc / 5) + "░" * (20 - int(acc / 5))
    print(f"  {name:<48} {acc:>5.1f}% {bar} {c}/{t}")

total_acc = correct / total * 100 if total > 0 else 0
print(f"\n{'='*70}")
print(f"  TOPLAM DOĞRULUK: {total_acc:.1f}% ({correct}/{total})")
print(f"{'='*70}")

if total_acc >= 90:
    print("  ✅ Mükemmel! Model üretime hazır.")
elif total_acc >= 80:
    print("  ⚠️ İyi ama geliştirilebilir. Fine-tuning parametrelerini ayarla.")
elif total_acc >= 60:
    print("  ⚠️ Orta. Daha fazla epoch veya daha iyi augmentation dene.")
else:
    print("  ❌ Düşük. Dataset veya mimariyi gözden geçir.")

# En çok karıştırılan sınıflar
print("\n📊 En çok karıştırılan sınıflar:")
misclassifications = []
for true_label, preds in confusion.items():
    for pred_label, count in preds.items():
        if true_label != pred_label and count > 0:
            misclassifications.append((true_label, pred_label, count))

misclassifications.sort(key=lambda x: x[2], reverse=True)
for true_l, pred_l, count in misclassifications[:10]:
    print(f"  {true_l} → {pred_l}: {count} kez")
