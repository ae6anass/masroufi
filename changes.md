- i need you to add a buton at the last of the categories like a add new categorie 
- and for stats add a buttoon to download an pdf file of it or an csv file 
- # Task: Add an AI Monthly Financial Coach to the "Comparer deux mois" Section

## Context
Look at the existing **"Comparer deux mois"** card in the codebase, which compares **Mois A** (e.g., Novembre 2026) and **Mois B** (e.g., Octobre 2026) across **Revenus**, **Dépenses**, and **Solde**, as well as the expense breakdown by category (*Loyer, Nourriture, École, Diesel, Épargne, Cadeaux famille, Femme, Aïd/Voyages, Eau/Élec/Gaz, Auto, Huile/Miel, Hammam/Coiffeur, Imprévus*).

## Requirements

### 1. AI Financial Analysis Service
Create a backend/service function (using the Gemini API or the project's existing AI provider) that accepts the structured JSON financial data for **Mois A** and **Mois B**:
- Total `Revenus`, total `Dépenses`, and net `Solde` for both months.
- Category-by-category spending breakdown for both months.

Configure the AI system prompt with the following behavior:
- **Language & Tone:** Respond in clear, encouraging, natural **French** matching the app's UI. Act like a supportive, insightful personal finance coach.
- **Compliments & Wins:** Highlight positive achievements first (e.g., higher *Solde*, increased *Épargne*, reduced discretionary spending compared to the previous month) and congratulate the user genuinely.
- **Actionable Advice:** Identify the top 2–3 categories where spending increased significantly or impacted the budget, and give concrete, realistic tips to improve next month.
- **Structured Output:** Return a clean JSON object so the UI can render it neatly:
  ```json
  {
    "headline": "Short encouraging summary sentence",
    "compliments": ["Win 1", "Win 2"],
    "advice": ["Actionable tip 1", "Actionable tip 2"],
    "focus_category": "Category name to watch next month"
  }

  - authentification (admin and like 9 users )
  - add a way to like combine two users like they are a couple that lives in one house 
  - and add objectif part llike a trip or a car or something the user want to buy or achieve 
  