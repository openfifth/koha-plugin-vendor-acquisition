# Idea: e-procurement punch-out adapters (cXML PunchOut, OCI)

Status: parked idea, waiting for a real need. Nothing is built.

## Origin

This plugin implements a bespoke "punch-out" cart transfer defined by
Kreablo with Adlibris (see the API document linked in `README.md`). The
user fills a cart on the vendor's website, the vendor's page then POSTs the
cart to the library's Koha through the user's browser, Koha stores it and
shows a review screen, and on confirmation it creates the basket, orders,
items and records.

cXML PunchOut and OCI (SAP Open Catalog Interface) are established
standards with the same shape, so the same machinery could serve more
suppliers. This note records what we worked out so it need not be redone.

## The two standards in brief

### OCI (Open Catalog Interface)

- Buyer system sends the browser to the supplier catalogue URL with
  `USERNAME`, `PASSWORD` and a `HOOK_URL`.
- At the end the supplier's page POSTs, through the browser, form fields to
  `HOOK_URL`: `NEW_ITEM-DESCRIPTION[n]`, `NEW_ITEM-QUANTITY[n]`,
  `NEW_ITEM-UNIT[n]`, `NEW_ITEM-PRICE[n]`, `NEW_ITEM-CURRENCY[n]`,
  `NEW_ITEM-VENDOR[n]`, `NEW_ITEM-EXT_PRODUCT_ID[n]`, and others.
- No server-to-server call. This is the cheaper one and the nearest to what
  the plugin already does.

### cXML PunchOut

- Server-to-server `PunchOutSetupRequest` (XML over HTTPS, with `From`,
  `To`, `Sender` credentials and a `BuyerCookie`) to the supplier, which
  answers with a `StartPage` URL; the browser is sent there.
- At the end the supplier's page POSTs a `PunchOutOrderMessage` (cXML) to
  the `BrowserFormPost` URL given in the setup request.
- Needs an outbound client and a cXML parser (XML::LibXML is already a Koha
  dependency) as well as the receiving endpoint.

## Proposed design

- One plugin, protocol adapters inside it: not separate plugins. Plugins have
  no dependency mechanism in Koha, and the review screen, vendor mapping,
  default item values, permission and token handling should be shared.
- Each adapter turns its wire format into the plugin's existing order
  structure (`Order.pm` / `OrderRecord.pm` / `OrderItem.pm`) and everything
  after that is unchanged.
- Per-supplier configuration: protocol, credentials or shared secret,
  endpoint URLs; reuse the existing vendor mapping.
- Build OCI first, then cXML, and test against a mock supplier.

## Known weaknesses

- E-procurement carts carry supplier part numbers, descriptions, prices and
  classifications, not bibliographic data. ISBN may only be in an extrinsic
  field, so record matching and creation will be weaker than with the
  Kreablo format, which can carry a MARC record.
- In most real deployments the buyer is the procurement platform (Ariba,
  Coupa, Jaggaer, SAP), not the library system, so Koha acting as the
  punch-out buyer is unusual.
- The demand we actually see in our own plugins points the other way: Koha
  sending purchase orders and invoices to ERP systems.

## Before starting

1. Confirm a customer or supplier genuinely needs punch-out into Koha.
2. Get a test account or a sandbox from at least one supplier using the
   standard.
3. Read the current cXML (DTD 1.2.x) and OCI 4.0 specifications and map their
   fields to the order structure above.

## Related Koha bugs

- 44551: plugin type `acquisitions` and wrapper menu (patches attached).
- 44552: `after_acquisition_action` plugin hook (patch attached).
- 34355: automated MARC record ordering process (overlaps with matching and
  import).
