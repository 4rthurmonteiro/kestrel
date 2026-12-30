/// The starter `kestrel.yaml` written by `kestrel init`.
///
/// It parses and validates as is, so `kestrel doctor` passes on a fresh
/// setup. The example ids are placeholders to replace with your own.
const kestrelYamlTemplate = r'''
# Kestrel configuration.
# Reference: https://github.com/4rthurmonteiro/kestrel/blob/main/docs/ARCHITECTURE.md#configuration
#
# Credentials never go in this file. They live in ~/.kestrel/credentials.yaml.

# Currency every revenue figure is converted to (ISO 4217).
report_currency: BRL

# Store countries to research and track (two-letter codes, lower case).
countries: [br, us]

# Optional, for App Store campaign links: the provider token (pt) shown in
# App Store Connect, Analytics, Acquisition, Campaigns, Generate a link.
# app_store_provider_token: "000000"

apps:
  # A paid app.
  - id: my-paid-app                 # kebab case, used in commands
    name: My Paid App
    # about: A roguelike deckbuilder. # optional: what the app is, for drafting replies to reviews
    model: paid                     # paid or free
    app_store_id: "0000000000"      # from the App Store URL: apps.apple.com/app/id<this>
    # app_store_sku: CARDS01        # optional: the SKU in App Store Connect, links in-app sales to the app
    play_package: com.example.paid  # from the Google Play URL: details?id=<this>
    seeds: [card game, deckbuilder] # starting keywords for research
    track: [card game]              # keywords to record rankings for every day
    # github_repo: owner/repo       # optional: where "Open an issue" on a review files it

  # A free app with ads and subscriptions.
  # - id: my-free-app
  #   name: My Free App
  #   model: free
  #   monetization: [ads, subscription]
  #   play_package: com.example.free
  #   admob_app_ids: ["ca-app-pub-0000000000000000~0000000000"]
  #   ga4_property: "000000000"     # Firebase Analytics is a GA4 property
  #   seeds: [solitaire]

# Website data from Google Search Console (optional).
# website:
#   search_console_property: sc-domain:example.com
#   sitemap: https://example.com/sitemap.xml  # sent to Google when it changes, and its pages checked
#   drafts_dir: content/drafts      # where `kestrel content draft` saves drafts
#   draft_template: draft.md        # your site's post format, with placeholders like %keyword%
#   posts_dirs: [content/blog]      # posts already written, so they are not suggested again

# Storage (optional).
# storage:
#   database: ~/.kestrel/kestrel.db
#   raw_response_retention_days: 30
''';
