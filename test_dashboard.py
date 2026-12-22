import unittest

from streamlit.testing.v1 import AppTest

from analytics_core import load, select


class DashboardTests(unittest.TestCase):
    def test_totals(self):
        data = load()
        orders, delivered, sales, paid = select(data)
        self.assertEqual((len(orders), len(delivered), len(sales)), (99441, 96478, 110197))
        self.assertEqual(sales.price.sum(), 1322149811)
        self.assertEqual(paid.paid.sum(), 1542246177)
        self.assertEqual(delivered.buyer.nunique(), 93358)
        self.assertEqual((delivered.buyer.value_counts() > 1).sum(), 2801)
        self.assertEqual((delivered.timing == "On Time").sum(), 89936)
        self.assertEqual(select(data, state="SP")[2].price.sum(), 506763316)
        self.assertEqual(select(data, category="Health Beauty")[2].price.sum(), 123313172)
        self.assertEqual(sales.loc[sales.month == "2018-07", "price"].sum(), 86795346)

    def test_pages(self):
        app = AppTest.from_file("app.py", default_timeout=45).run()
        for filters in [(), ("2018","SP","Health Beauty"), ("2016","AC","Health Beauty")]:
            for widget, value in zip(app.selectbox, filters):
                widget.select(value)
            for i in range(5):
                app.radio[0].set_value(app.radio[0].options[i]).run()
                self.assertFalse(app.exception)
                if len(app.metric):
                    self.assertEqual(len(app.metric), 4)
        app.button[0].click().run()
        self.assertEqual(app.metric[0].value, "97.02%")


if __name__ == "__main__":
    unittest.main()
