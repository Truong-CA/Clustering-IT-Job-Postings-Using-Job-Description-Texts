# Clustering IT Job Postings from Job Description Texts

Text-mining pipeline that scrapes IT job postings from [VietnamWorks](https://www.vietnamworks.com), cleans bilingual (Vietnamese / English) job descriptions, and groups them into job segments with unsupervised clustering. The goal is to see which roles and skill sets dominate the Vietnamese IT job market, without relying on labels typed by recruiters.

## Overview

| Item | Value |
|---|---|
| Source | VietnamWorks, IT category |
| Raw records scraped | 814 |
| Postings kept after cleaning | 753 |
| English / Vietnamese postings | 399 / 354 (353 after removing empty documents) |
| Clustering | K-Means, K = 10 |
| Representations | TF-IDF (with PMI bigrams) · BERT (English) · PhoBERT (Vietnamese) |
| Enrichment | NER (spaCy, English) · RAKE keywords (English) |

## Pipeline

1. **Scraping**: Selenium collects posting links, BeautifulSoup extracts details. Saved as JSON: `url, title, views, job_description, job_requirements, crawled_at`.
2. **Cleaning**: lowercase, remove symbols and digits, drop rows with missing text, detect language with `langdetect` and keep only Vietnamese and English postings.
3. **NLP preprocessing**
   - English: NLTK stopwords, spaCy POS filtering and lemmatization.
   - Vietnamese: `underthesea` word tokenization, a Vietnamese stopword list (`stopwords-vi.txt`), UDPipe POS filtering.
   - Frequent word pairs merged into bigrams with PMI (e.g. `front_end`, `business_analyst`).
4. **Representation**
   - TF-IDF on bigram-merged tokens.
   - Contextual embeddings: `bert-base-uncased` (English, max length 128) and PhoBERT (Vietnamese).
5. **Clustering**: K-Means (`random_state=42`, `n_init=10`) with K = 10. Silhouette score was computed for K = 2 to 14.
6. **Interpretation**: top TF-IDF centroid keywords, most frequent job titles per cluster, NER entities and RAKE keywords.

## Results

### English postings, TF-IDF + K-Means (399 postings)

The cluster sizes and keywords below come from the saved outputs in `Ketqua_phancum/`. The labels in the last column are my reading of the top keywords.

| Cluster | Size | Top keywords | Interpretation |
|---|---|---|---|
| 3 | 88 | automation, testing, process, requirement, software_development | QA / testing and automation |
| 7 | 58 | business_analyst, process, product, partner, solution, delivery | Business analysis and product delivery |
| 1 | 52 | datum (data), bank, information_security, core_banking, analysis | Data, banking and information security |
| 6 | 51 | support, site, activity, cross_functional, management, report | Support, operations and team management |
| 2 | 47 | network, security, infrastructure, backup, service | Network, security and infrastructure |
| 4 | 40 | design, front_end, html_css, game, web_mobile, git | Front-end, web/mobile and game development |
| 5 | 30 | model, loyalty, e_commerce, campaign, crm, data_analytic | Marketing / CRM data analytics |
| 8 | 20 | java_spring, node_js, vue_js, sql_server, apis | Backend development (Java, Node.js, SQL) |
| 0 | 10 | marketing_campaign, sign_bonus, technical_lead, global_ecommerce | One employer's repeated .NET / React tech-lead postings |
| 9 | 3 | software_engineer, strong_communication | Generic engineer postings |

### Vietnamese postings

K-Means with K = 10 on TF-IDF (354 postings) and on PhoBERT embeddings (353 postings). Cluster sizes, keywords and title distributions are in `Ketqua_phancum/`. Keywords show recurring themes such as software testing (`kiểm_thử`), data (`dữ_liệu`), systems operations (`vận_hành`, `quản_trị`) and solution deployment (`giải_pháp`, `triển_khai`).

### Cluster quality

| Setting | Silhouette |
|---|---|
| English TF-IDF, K = 10 | 0.008 |
| English TF-IDF, K = 14 (highest tested) | 0.013 |

The silhouette scores are close to 0, which is typical for high-dimensional sparse TF-IDF text and means the clusters **overlap heavily** rather than forming sharply separated groups. K = 10 was chosen for interpretability, not because it maximizes silhouette. The clusters are useful for exploring themes, not as a precise classifier of job roles. Silhouette scores for the BERT and PhoBERT embeddings are not reported in the notebooks.

## Key findings

- Testing/QA, business analysis and data/security roles form the largest English segments.
- Distinct technology stacks (Java/Node/Vue, front-end/game, network/security) separate reasonably well by keyword.
- Some very small clusters are produced by **template-like postings from a single employer**, not by genuinely distinct roles.
- Many job titles mix several specialties, so a single title does not map cleanly to one cluster.

## Limitations

- No ground-truth labels, so evaluation is by silhouette and manual inspection of keywords and titles.
- Low silhouette scores (see above). K was not tuned beyond the silhouette scan.
- Only about 750 postings from one site, collected in a single snapshot.
- NER and RAKE are applied to English postings only.
- Bilingual postings are analyzed separately (English and Vietnamese), not in a shared space.

## Repository structure

```
Crawl_data.ipynb            # Selenium + BeautifulSoup scraper
Project_2A_EN.ipynb         # English pipeline: preprocessing, NER, RAKE, TF-IDF, BERT, K-Means
Project_2A_VN.ipynb         # Vietnamese pipeline: tokenization, TF-IDF, PhoBERT, K-Means
2A.R, BaoCao.Rmd            # R (udpipe) analysis and report
data/                       # cleaned datasets and raw JSON
backup_data/                # raw scraped JSON backup
matran_TDM_TF-IDF/          # TF-IDF and term-document matrices
Ketqua_phancum/             # clustering outputs (CSV)
stopword/, stopwords-vi.txt # Vietnamese stopwords
```

## Run it

```bash
git clone https://github.com/Truong-CA/Clustering-IT-Job-Postings-Using-Job-Description-Texts.git
cd Clustering-IT-Job-Postings-Using-Job-Description-Texts
pip install pandas numpy scikit-learn matplotlib seaborn wordcloud nltk spacy underthesea langdetect rake-nltk transformers torch selenium beautifulsoup4
python -m spacy download en_core_web_sm
```

- Run `Project_2A_EN.ipynb` or `Project_2A_VN.ipynb` on the files in `data/` to reproduce the clustering. No scraping is needed.
- To scrape again, run `Crawl_data.ipynb`. You need a ChromeDriver that matches your Chrome version.

Tested with Python 3.10.

## Author

Nguyễn Đức Trường · [GitHub](https://github.com/Truong-CA)
