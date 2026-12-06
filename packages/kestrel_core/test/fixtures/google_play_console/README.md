# Google Play Console fixtures

**Synthetic.** Written by hand from the column names in Google's help page
"Download and export monthly reports", because recording real ones needs a
Play Console account. The numbers are made up. Statistics files are UTF-16
with a byte order mark, like the real exports; the sales report is a zip
with a UTF-8 CSV inside. Replace them with real files (amounts changed) once
an account is connected.

Bucket paths they stand for:

- `stats/store_performance/store_performance_com.example.cards_202612_country.csv`
- `stats/store_performance/store_performance_com.example.cards_202612_traffic_source.csv`
- `stats/installs/installs_com.example.cards_202612_country.csv`
- `sales/salesreport_202612.zip`
- `financial-stats/subscriptions/subscriptions_com.example.cards_pro_monthly_202612_country.csv`
