# 🔬 Breast Cancer Diagnosis Pipeline: CNNs + LLM

<p align="center">
  <img src="architecture.svg" alt="Pipeline Architecture" width="100%"/>
</p>

<p align="center">
  <a href="https://www.python.org/"><img src="https://img.shields.io/badge/Python-3.10-blue?logo=python&logoColor=white" alt="Python"/></a>
  <a href="https://www.tensorflow.org/"><img src="https://img.shields.io/badge/TensorFlow-2.x-FF6F00?logo=tensorflow&logoColor=white" alt="TensorFlow"/></a>
  <a href="https://huggingface.co/mistralai/Mistral-7B-Instruct-v0.2"><img src="https://img.shields.io/badge/Mistral--7B-Instruct%20v0.2-purple?logo=huggingface&logoColor=white" alt="Mistral-7B"/></a>
  <a href="https://www.kaggle.com/datasets/ambarish/breakhis"><img src="https://img.shields.io/badge/Dataset-BreakHis-20BEFF?logo=kaggle&logoColor=white" alt="BreakHis"/></a>
  <img src="https://img.shields.io/badge/License-MIT-green" alt="MIT License"/>
</p>

---

> **A novel end-to-end pipeline that combines CNN-based histopathological image classification with a Large Language Model (LLM) to generate structured, human-readable medical reports — bridging the gap between AI predictions and clinical decision-making.**

---

## 📌 Table of Contents
- [Overview](#overview)
- [Pipeline Architecture](#pipeline-architecture)
- [Dataset](#dataset)
- [Methodology](#methodology)
- [Results](#results)
- [Project Structure](#project-structure)
- [Getting Started](#getting-started)
- [Notebooks](#notebooks)
- [Citation](#citation)
- [Author](#author)

---

## Overview

Breast cancer remains one of the leading causes of cancer-related mortality worldwide. Accurate and early histopathological diagnosis is critical for treatment planning. While CNNs have dramatically improved image classification accuracy, their outputs — simple numeric labels — are difficult for clinicians to act on directly.

This project addresses that gap through a **two-stage pipeline**:

1. **CNN Classification** — A fine-tuned DenseNet121 classifies histopathological images from the BreakHis dataset into binary categories (benign/malignant) and then into one of eight specific tumor subtypes.
2. **LLM Report Generation** — The classification output is passed as a prompt to **Mistral-7B**, which generates comprehensive, structured medical reports covering diagnosis summary, pathological characteristics, clinical implications, and treatment recommendations.

The generated reports are evaluated with **ROUGE** and **BERTScore** metrics, demonstrating strong alignment with clinical documentation standards.

---

## Pipeline Architecture

```
BreakHis Images
      │
      ▼
┌─────────────────────┐
│   Preprocessing     │
│  • Resize 224×224   │
│  • CLAHE            │
│  • Augmentation     │
└────────┬────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│            DenseNet121 (fine-tuned)     │
│                                         │
│   ┌─────────────────────────────────┐   │
│   │   Binary Classifier             │   │
│   │   Benign vs. Malignant (~93%)   │   │
│   └──────────┬──────────────────────┘   │
│              │                          │
│    ┌─────────┴──────────┐               │
│    ▼                    ▼               │
│  Benign Model       Malignant Model     │
│  4 subtypes (~90%)  4 subtypes (~88%)   │
└───────────┬─────────────────────────────┘
            │  e.g. "Benign: Fibroadenoma"
            ▼
┌───────────────────────────────────────┐
│         Mistral-7B LLM                │
│  (4-bit quantized, HuggingFace)       │
│  Generates structured medical report  │
└────────────────┬──────────────────────┘
                 │
                 ▼
┌───────────────────────────────────────┐
│          Evaluation                   │
│   • ROUGE-1 / ROUGE-2 / ROUGE-L       │
│   • BERTScore P / R / F1              │
└───────────────────────────────────────┘
```

---

## Dataset

The **BreakHis (Breast Cancer Histopathological Image Classification)** dataset is used throughout this project.

| Property | Details |
|---|---|
| Total Images | 9,109 |
| Patients | 82 |
| Image Format | RGB, 700×460 px |
| Magnifications | 40×, 100×, 200×, 400× |
| Resolution (model input) | 224×224 px |

### Tumor Subtypes

| Category | Subtypes |
|---|---|
| **Benign** | Fibroadenoma, Tubular Adenoma, Phyllodes Tumor, Adenosis |
| **Malignant** | Ductal Carcinoma, Lobular Carcinoma, Mucinous Carcinoma, Papillary Carcinoma |

📥 **Download:** [BreakHis on Kaggle](https://www.kaggle.com/datasets/ambarish/breakhis)

---

## Methodology

### 1. Image Preprocessing
- **CLAHE** (Contrast Limited Adaptive Histogram Equalization) applied in LAB color space to enhance structural detail in histopathological images.
- **Augmentation:** random rotation (±20°), horizontal/vertical flipping, zoom (±20%), width/height shifts.
- **Normalization** to [0, 1] range.
- Stratified train/validation/test split (70/15/15).

### 2. CNN Architecture — DenseNet121
- Pretrained on ImageNet; last 30 layers unfrozen for fine-tuning.
- **Head:** GlobalAveragePooling2D → Dense(256, ReLU) → Dropout(0.4) → Output.
- **Binary model:** sigmoid output, binary cross-entropy loss.
- **Subtype models:** softmax output, sparse categorical cross-entropy.
- Optimizer: Adam (lr=1e-4); callbacks: EarlyStopping, ReduceLROnPlateau, ModelCheckpoint.

### 3. Two-Stage Classification
1. Binary classifier determines if the image is **benign** or **malignant**.
2. The corresponding subtype classifier identifies the specific tumor type.
3. Output: a label string such as `"Malignant: Ductal Carcinoma"`.

### 4. LLM Report Generation — Mistral-7B
- Model: `mistralai/Mistral-7B-Instruct-v0.2` via HuggingFace Transformers.
- Loaded with **4-bit NF4 quantization** (bitsandbytes) for GPU efficiency.
- The classification label is formatted into an instruction prompt; Mistral-7B generates a comprehensive medical report covering:
  - Diagnosis summary
  - Pathological characteristics
  - Clinical implications
  - Treatment and follow-up recommendations

### 5. Evaluation
- **ROUGE** (ROUGE-1, ROUGE-2, ROUGE-L) — lexical overlap with reference clinical reports.
- **BERTScore** (Precision, Recall, F1) — semantic similarity using contextual embeddings.

---

## Results

### Classification Performance

| Model | Accuracy | Notes |
|---|---|---|
| Binary (Benign vs. Malignant) | ~93% | Sigmoid output |
| Benign Subtype Classifier | ~90% | 4-class softmax |
| Malignant Subtype Classifier | ~88% | 4-class softmax |

- **Macro-averaged F1-scores** were high across all subtype classes, indicating robust performance even with class imbalance.

### Report Quality

| Metric | Score |
|---|---|
| ROUGE-1 F1 | High lexical overlap |
| ROUGE-L F1 | Strong sequential match |
| BERTScore F1 | Strong semantic alignment |

Generated reports demonstrated strong alignment with real clinical documents and maintained high readability and interpretability.

---

## Project Structure

```
breast-cancer-diagnosis-cnn-llm/
│
├── architecture.svg                          # Pipeline architecture diagram
│
├── notebooks/
│   ├── 01_breast_cancer_classification.ipynb # CNN training & evaluation
│   └── 02_llm_medical_report_generation.ipynb# Mistral-7B report generation & eval
│
├── requirements.txt                          # Python dependencies
└── README.md
```

---

## Getting Started

### Prerequisites
- Python 3.10+
- CUDA-capable GPU (recommended for Notebook 2)
- [BreakHis dataset](https://www.kaggle.com/datasets/ambarish/breakhis) downloaded

### Installation

```bash
git clone https://github.com/mary270/breast-cancer-diagnosis-cnn-llm.git
cd breast-cancer-diagnosis-cnn-llm
pip install -r requirements.txt
```

### Running the Notebooks

**Step 1 — Train CNN classifiers:**
```bash
jupyter notebook notebooks/01_breast_cancer_classification.ipynb
```
Update `DATASET_PATH` in cell 2 to point to your local BreakHis directory. The notebook will save three model files: `binary_model.h5`, `benign_subtype_model.h5`, `malignant_subtype_model.h5`.

**Step 2 — Generate medical reports:**
```bash
jupyter notebook notebooks/02_llm_medical_report_generation.ipynb
```
Requires a GPU. Uses Mistral-7B via HuggingFace (internet connection needed for first run). Accepts the classification outputs from Step 1.

---

## Notebooks

| # | Notebook | Description |
|---|---|---|
| 1 | [`01_breast_cancer_classification.ipynb`](notebooks/01_breast_cancer_classification.ipynb) | Data loading, CLAHE preprocessing, augmentation, DenseNet121 training (binary + subtype), evaluation, model saving |
| 2 | [`02_llm_medical_report_generation.ipynb`](notebooks/02_llm_medical_report_generation.ipynb) | Prompt engineering, Mistral-7B inference (4-bit), report generation, ROUGE + BERTScore evaluation |

---

## Key Advantages

- **Clinical interpretability** — doctors receive structured, readable reports instead of raw numeric predictions.
- **Subtype-specific insights** — tailored narratives for each of the 8 tumor subtypes.
- **Scalability** — the pipeline can be adapted to other medical imaging datasets with minimal changes.
- **Transparency** — ROUGE and BERTScore metrics validate both the structure and semantic accuracy of generated reports.

---

## Citation

If you use this project in your research, please cite:

```bibtex
@misc{rafaqat2025breastcancer,
  author    = {Maryam Rafaqat},
  title     = {From Microscopic Images to Medical Reports: A Pipeline for Breast Cancer Diagnosis Using CNNs and LLMs},
  year      = {2025},
  url       = {https://medium.com/@maryamrafaqat88/from-microscopic-images-to-medical-reports-a-pipeline-for-breast-cancer-diagnosis-using-cnns-and-7ea6a7fe567f},
  note      = {GitHub: https://github.com/mary270/breast-cancer-diagnosis-cnn-llm}
}
```

---

## Author

**Maryam Rafaqat**  
MS Computer Science — FAST-NUCES

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Maryam%20Rafaqat-0077B5?logo=linkedin&logoColor=white)](https://www.linkedin.com/in/maryam-rafaqat-462b1a139/)
[![GitHub](https://img.shields.io/badge/GitHub-mary270-181717?logo=github&logoColor=white)](https://github.com/mary270)
[![Medium](https://img.shields.io/badge/Medium-@maryamrafaqat88-12100E?logo=medium&logoColor=white)](https://medium.com/@maryamrafaqat88)

---

## License

This project is licensed under the **MIT License**.
