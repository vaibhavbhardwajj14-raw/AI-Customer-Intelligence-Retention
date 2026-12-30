# AI-Powered Customer Intelligence & Retention System

An end-to-end customer analytics project that combines SQL, Python, Generative AI, and n8n automation to analyze customer behavior, perform RFM segmentation, identify retention opportunities, and generate AI-powered business insights.

## Project Overview

Customer retention is an important business objective for e-commerce companies. Understanding customer purchasing behavior, identifying valuable customer segments, and recognizing potential churn risks can help businesses make better decisions.

This project develops a customer intelligence and retention analytics pipeline using a synthetic e-commerce dataset containing customer, product, order, interaction, and marketing campaign information.

The solution combines database analysis, Python data processing, AI-generated insights, and workflow automation.

## Business Objectives

- Analyze customer purchasing behavior and revenue contribution.
- Identify customer segments using RFM analysis.
- Understand repeat purchasing patterns.
- Identify customers who may require retention attention.
- Generate AI-powered customer intelligence reports.
- Automate report processing and JSON output generation.

## Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Database management and SQL analytics |
| Python | Data extraction, cleaning, and analysis |
| Pandas & NumPy | Data manipulation and numerical analysis |
| SQLAlchemy | Database connectivity |
| Matplotlib & Seaborn | Data visualization capabilities |
| Groq Key | Generative AI-powered customer insights |
| Llama 3.3 replacement model | AI report generation using `openai/gpt-oss-120b` |
| n8n | Workflow automation |
| Docker | Running n8n and storing workflow files |
| JSON | Structured report output |

## Dataset Overview

The project uses a synthetic e-commerce customer dataset.

| Table | Records |
|---|---:|
| Customers | 300 |
| Products | 30 |
| Orders | 1,500 |
| Order Items | Approximately 3,750 |
| Customer Interactions | 1,200 |
| Marketing Campaigns | 900 |

**Note:** The dataset is synthetically generated for educational and analytical purposes. It does not represent real customer transactions.

## Database Architecture

The PostgreSQL database contains six tables:

1. `customers`
2. `products`
3. `orders`
4. `order_items`
5. `customer_interactions`
6. `marketing_campaigns`

The database was designed to support customer purchase analysis, segmentation, retention analysis, and marketing performance evaluation.

## SQL Analysis

SQL was used to perform business-oriented customer analytics.

Key analyses include:

- Overall customer purchase KPIs.
- Top customers by revenue.
- Customer order frequency classification.
- Average order value analysis.
- Acquisition channel performance.
- RFM (Recency, Frequency, Monetary) analysis.
- Customer segmentation.
- Revenue contribution by customer segment.
- Repeat versus one-time customer analysis.
- Monthly repeat purchase analysis.
- Customer churn-risk classification.

### RFM Customer Segmentation

Customers were analyzed using three dimensions:

- **Recency:** How recently a customer made a purchase.
- **Frequency:** How frequently a customer purchased.
- **Monetary:** How much revenue a customer generated.

Customer segments include:

- Champions
- Loyal Customers
- Recent Customers
- At Risk
- Needs Attention

## Python Analytics Pipeline

Python was used to connect PostgreSQL, extract datasets, clean customer information, and perform analytical processing.

Implemented components:

1. Database connection using SQLAlchemy.
2. Extraction of six database tables into CSV files.
3. Data cleaning and preprocessing using Pandas.
4. Customer revenue and purchase analysis.
5. RFM customer segmentation.
6. AI-powered customer retention insight generation.

## Generative AI Integration

Groq Key was integrated with Python to generate a customer intelligence and retention report.

The AI analysis covers:

- Customer data observations.
- Purchasing behavior.
- Customer segmentation insights.
- Retention opportunities.
- Potential churn risks.
- Revenue growth opportunities.
- Business recommendations.
- Executive summary.

The AI report is generated using the `openai/gpt-oss-120b` model.

**Generated output:**

`reports/ai_customer_retention_insights.txt`

## n8n Workflow Automation

An n8n workflow was developed to automate the processing of the AI-generated customer retention report.

**Workflow Name:** AI Customer Retention & Intelligence Automation

### Workflow Sequence

1. Manual Trigger
2. Read Customer Retention AI Report
3. Extract From File
4. Code in JavaScript
5. IF Condition
6. Edit Fields
7. Convert to File
8. Read/Write Files from Disk

### Automation Process

- Reads the AI-generated text report.
- Extracts readable text from the input file.
- Structures report content with project metadata and execution timestamp.
- Validates that the report contains non-empty content.
- Converts structured data into JSON format.
- Saves the final JSON file inside Docker storage.

**Final automated output:**

`customer_retention_report.json`

## Project Folder Structure

```text
02_AI_Customer_Intelligence_Retention/
│
├── data/
│   ├── raw/
│   └── processed/
│
├── sql/
│   ├── 01_database_schema.sql
│   ├── 02_data_validation.sql
│   ├── 03_customer_analysis.sql
│   ├── 03_generate_sample_data.sql
│   ├── 04_customer_segmentation.sql
│   └── 05_customer_retention.sql
│
├── python/
│   ├── 01_database_connection.py
│   ├── 02_data_extraction.py
│   ├── 03_data_cleaning.py
│   ├── 04_customer_analysis.py
│   ├── 05_customer_segmentation.py
│   └── 06_ai_retention_insights.py
│
├── n8n/
├── reports/
├── screenshots/
│
├── README.md
├── workflow_notes.md
└── requirements.txt
```

## Installation & Setup

### 1. Clone the Repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### 2. Install Dependencies

```bash
pip install -r requirements.txt
```

### 3. Configure PostgreSQL

- Install PostgreSQL and pgAdmin.
- Create a database named `CUSTOMER_INTELLIGENCE_DB`.
- Execute the SQL scripts in the appropriate sequence.
- Configure database credentials in the Python database connection script.

### 4. Configure Groq Key

Create an key through Groq Console.

Set the key as an environment variable:

**Windows PowerShell:**

```powershell
$env:GROQ_KEY="YOUR_KEY"
```

Alternatively, the Python script securely prompts for the key when it is not available as an environment variable.

Never upload keys, passwords, or other credentials to GitHub.

### 5. Run Python Scripts

Run the scripts from the project directory in sequence:

```bash
python python/01_database_connection.py
python python/02_data_extraction.py
python python/03_data_cleaning.py
python python/04_customer_analysis.py
python python/05_customer_segmentation.py
python python/06_ai_retention_insights.py
```

### 6. Run n8n Workflow

- Run n8n using Docker.
- Configure the workflow as documented in `workflow_notes.md`.
- Make the generated AI report accessible to the n8n container.
- Execute the workflow manually.
- Verify the generated JSON output.

## Project Outputs

| Output | Description |
|---|---|
| Cleaned CSV files | Processed customer datasets |
| Customer revenue analysis | Customer purchase and revenue insights |
| Customer segment analysis | Revenue contribution by segment |
| Customer RFM segmentation | Customer-level RFM scores and segments |
| Customer segment summary | Segment-level analytical summary |
| AI retention insights | Groq-generated customer intelligence report |
| Customer retention JSON | Automated structured report generated by n8n |

## Business Value

This project demonstrates how traditional business intelligence techniques can be combined with Generative AI and workflow automation.

It provides a practical example of:

- Data-driven customer segmentation.
- Customer retention analysis.
- Revenue and purchasing behavior analysis.
- AI-assisted business reporting.
- Automated analytics workflows.
- Structured reporting for downstream business applications.

## Learning Outcomes

Through this project, I practiced:

- Relational database design and SQL analytics.
- Python-based data extraction and cleaning.
- RFM customer segmentation.
- Customer retention and churn-risk analysis.
- Generative AI integration through an Key.
- n8n workflow automation.
- Docker-based file handling.
- End-to-end analytics project development.

## Author

**Kumar Vaibhav**

Aspiring Data Analyst | Business Analyst

Interests: SQL, Python, Power BI, Tableau, Generative AI, and Business Intelligence.
