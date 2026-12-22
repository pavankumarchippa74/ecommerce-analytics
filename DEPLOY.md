# Streamlit deployment

Use Python 3.13. From the repository root run

```sh
python -m pip install -r requirements.txt
python -m unittest test_dashboard
python -m streamlit run app.py
```

The app reads docs/snapshot.json.gz directly. No secrets or running database are required. Only maintainers refreshing the snapshot need local cleaned files and `python build_dashboard.py`. The extract uses integer centavos, month, state, category, timing, payment method and surrogate order and buyer numbers. Source identifiers and comments are excluded.

## Community Cloud

1. Sign in to [Community Cloud](https://share.streamlit.io/) and connect GitHub.
2. Choose Create app and deploy a public app from GitHub. Select `pavankumarchippa74/ecommerce-analytics`, branch `main`, entry point `app.py`.
3. In Advanced settings choose Python 3.13. Leave secrets empty. Deploy and verify the public app in a signed-out browser.
4. Replace the link with id streamlit in docs/index.html with the verified app URL and label it Open Streamlit dashboard. Push to main to refresh Pages.

GitHub Pages publishes docs/ from main. Its interactive browser report uses the same snapshot and runs independently of Streamlit. The downloadable kit contains a theme, DAX query and guide. Import the theme using View → Themes → Browse for themes.

## Interpretation

With a category selection, revenue and units use matching lines. Customer and logistics measures use matching orders once. Payments use the entire delivered basket because payment records have no item-level allocation. This explicit category behavior can differ from unrelated visuals in the original PBIX. Growth uses matching prior calendar periods, including previous years outside the selected year. Sales are delivered merchandise excluding freight. Payment and elapsed-day metrics follow the corrected DAX definitions.
