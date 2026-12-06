# App Store Connect fixtures

**Synthetic.** These files were written by hand from Apple's documented
column names, because recording real ones needs an App Store Connect
account. The numbers are made up. Replace them with real reports (with the
app ids and amounts changed) once an account is connected, and keep the
tests passing: a test that breaks then means Apple's format differs from
the documentation.

- `discovery.tsv`: App Store Discovery and Engagement Standard (analytics)
- `downloads.tsv`: App Downloads Standard (analytics)
- `discovery_detailed.tsv`: App Store Discovery and Engagement Detailed, with Campaign
- `downloads_detailed.tsv`, `downloads_detailed_2.tsv`: App Downloads Detailed, one day in two segments
- `sales.tsv`: Sales Summary, daily, version 1_1
- `subscription.tsv`: Subscription, daily, version 1_3
- `subscription_event.tsv`: Subscription Event, daily, version 1_3
