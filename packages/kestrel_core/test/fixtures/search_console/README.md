# Search Console fixtures

**Synthetic.** `query.json` was written by hand in the shape Google
documents for `searchAnalytics.query`, asked with the dimensions `date`,
`query`, `page` and `country`, because recording a real one needs a
verified property. The numbers are made up. Countries are ISO 3166-1
alpha-3 codes in lowercase, and `zzz` is an unknown country. Replace it
with a recorded response (with the queries and site changed) once a
property is connected, and keep the tests passing.
