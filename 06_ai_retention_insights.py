
import os
import getpass
import pandas as pd
from pathlib import Path
from groq import Groq

# --------------------------------------------------
# 1. Project folders
# --------------------------------------------------

project_folder = Path(__file__).resolve().parent.parent
processed_folder = project_folder / "data" / "processed"
reports_folder = project_folder / "reports"

reports_folder.mkdir(parents=True, exist_ok=True)

# --------------------------------------------------
# 2. Load cleaned customer datasets
# --------------------------------------------------

print("Loading cleaned customer datasets...")

csv_files = list(processed_folder.glob("cleaned_*.csv"))

if not csv_files:
    raise FileNotFoundError(
        "No cleaned CSV files found in data/processed/"
    )

business_data = ""

for file in csv_files:
    df = pd.read_csv(file)

    business_data += f"\n\nDATASET: {file.name}\n"
    business_data += f"Rows: {df.shape[0]}\n"
    business_data += f"Columns: {df.shape[1]}\n"

    business_data += "\nColumn names:\n"
    business_data += ", ".join(df.columns.astype(str))

    business_data += "\n\nMissing values:\n"
    business_data += df.isnull().sum().to_string()

    numeric_data = df.select_dtypes(include="number")

    if not numeric_data.empty:
        business_data += "\n\nNumerical summary:\n"
        business_data += numeric_data.describe().round(2).to_string()

    business_data += "\n\nSample records:\n"
    business_data += df.head(5).to_string(index=False)

print("Customer datasets loaded successfully.")

# --------------------------------------------------
# 3. Get Groq API key
# --------------------------------------------------

api_key = os.getenv("GROQ_API_KEY")

if not api_key:
    api_key = getpass.getpass("Enter Groq API Key: ")

client = Groq(api_key=api_key)

# --------------------------------------------------
# 4. Prepare AI prompt
# --------------------------------------------------

prompt = f"""
You are a professional Customer Intelligence and
Retention Analyst.

Analyse the following customer business datasets.

{business_data}

Prepare a professional Customer Intelligence and
Retention Report covering:

1. Overall customer data observations.
2. Customer purchasing behaviour.
3. Customer segmentation insights, if available.
4. Customer retention opportunities.
5. Potential customer churn risks.
6. Revenue growth opportunities.
7. Business recommendations.
8. A concise executive summary.

Use actual evidence from the supplied data.
Do not invent metrics or unsupported figures.
Clearly mention when information is unavailable.
Write the report in professional business English.
"""

# --------------------------------------------------
# 5. Generate AI insights using Groq
# --------------------------------------------------

try:

    print("\nGenerating AI customer retention insights...")

    response = client.chat.completions.create(
        model="openai/gpt-oss-120b",
        messages=[
            {
                "role": "system",
                "content": "You are an expert Customer Intelligence and Retention Analyst."
            },
            {
                "role": "user",
                "content": prompt
            }
        ],
        temperature=0.3,
        max_completion_tokens=3000
    )

    ai_report = response.choices[0].message.content

    if not ai_report:
        raise ValueError("The AI returned an empty report.")

    # --------------------------------------------------
    # 6. Save AI report
    # --------------------------------------------------

    output_file = (
        reports_folder / "ai_customer_retention_insights.txt"
    )

    output_file.write_text(
        ai_report,
        encoding="utf-8"
    )

    print("\nAI CUSTOMER RETENTION REPORT")
    print("=" * 50)
    print(ai_report)

    print("\nReport saved successfully!")
    print(f"Location: {output_file}")

except Exception as error:

    print("\nAI insight generation failed!")
    print("Error:", error)
