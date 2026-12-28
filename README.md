# MENA & ASEAN E-Invoice Bug Samples (Free Synthetic Corpus)

A free, vendor-neutral set of **10 synthetic XML/JSON e-invoice payloads** reproducing the most common real-world clearance and validation rejections across:

- **Saudi Arabia — ZATCA Phase 2 (Fatoora)** (`phive-rules-zatca 3.4.9`, OASIS UBL 2.1, C14N11, Base64 TLV QR Tags 1–9)
- **Malaysia — LHDN MyInvois** (UBL 2.1 XML & JSON `v1.0–v1.3`)
- **Singapore — IRAS InvoiceNow / Peppol PINT SG 1.5.0** (*mandatory enforcement March 8, 2027*)

All data (company names, VAT numbers, TINs, UENs, UUIDs, and signatures) is **100% synthetic**. Safe for CI regression tests, ERP QA, n8n/Make workflows, and AI agent sandboxes.

---

## Sample Catalog (10 Real-World Rejection Traps)

| # | File | Regime | Bug Injected | Expected Rule ID(s) | Verdict |
| --- | --- | --- | --- | --- | --- |
| 01 | `samples/01_zatca_1halala_rounding_bug.xml` | ZATCA Phase 2 | Line `TaxAmount` (`15.01`) drifts **1 halala (`0.01`)** from `LineExtensionAmount × 15%` (`15.00`) | `MATH-HALALA-01`, `BR-KSA-51` | `ALLOW` *(warning)* |
| 02 | `samples/02_zatca_c14n11_hash_mismatch.xml` | ZATCA Phase 2 | QR TLV Tag 6 `InvoiceHash` does not match C14N11 SHA-256 Base64 digest of invoice body | `ZATCA-HASH-002` | `FIX_REQUIRED` |
| 03 | `samples/03_zatca_corrupt_qr_base64.xml` | ZATCA Phase 2 | Non-Base64 characters inside QR `EmbeddedDocumentBinaryObject` | `ZATCA-QR-001`, `XSD-UBL-1824` | `FIX_REQUIRED` |
| 04 | `samples/04_zatca_truncated_qr_tlv.xml` | ZATCA Phase 2 | TLV Tag 1 length declares 20 bytes when only 3 bytes remain in buffer | `ZATCA-QR-002`, `ZATCA-QR-003` | `FIX_REQUIRED` |
| 05 | `samples/05_zatca_simplified_missing_tag9.xml` | ZATCA Phase 2 | Simplified (`0200000`) Phase 2 QR omits mandatory Tag 9 (ZATCA CA signature) | `BR-KSA-F-14` | `FIX_REQUIRED` |
| 06 | `samples/06_zatca_invalid_vat_number.xml` | ZATCA Phase 2 | Supplier VAT number `123456789012345` fails Saudi `3...3` 15-digit rule | `BR-KSA-37`, `BR-KSA-40` | `FIX_REQUIRED` |
| 07 | `samples/07_myinvois_missing_supplier_tin.xml` | MyInvois XML | Supplier lacks `PartyIdentification/ID[@schemeID='TIN']` | `MYINV-SUP-001` | `FIX_REQUIRED` |
| 08 | `samples/08_myinvois_invalid_msic_json.json` | MyInvois JSON | Invalid 2-digit MSIC (`12`) and missing `LegalMonetaryTotal` block | `MYINV-JSON-SCHEMA`, `MYINV-SUP-002` | `FIX_REQUIRED` |
| 09 | `samples/09_pint_sg_150_wrong_gst_rate.xml` | PINT SG 1.5.0 | Category `SR` (Standard-Rated) billed at outdated `7%` instead of `9%` GST | `PINT-SG-GST-002` | `FIX_REQUIRED` |
| 10 | `samples/10_pint_sg_150_sbdh_mismatch.xml` | PINT SG 1.5.0 | SBDH envelope Sender/Receiver identifiers do not match UBL `EndpointID`s | `BR-SBDH-1`, `BR-SBDH-2` | `FIX_REQUIRED` |

---

## How to Test These Files for Free

### Option A — Run with Your Own Open-Source Stack
You can feed these files directly into:
- **[`phax/phive-rules`](https://github.com/phax/phive-rules)** (`phive-rules-zatca 3.4.9`, `pint-sg 1.5.0`, `pint-my 1.3.2`) + Saxon-HE / SaxonC-HE
- **[`schxslt/schxslt`](https://github.com/schxslt/schxslt)** (XSLT 2.0 Schematron compilation)
- **`lxml`** (OASIS UBL 2.1 XSD + C14N canonicalization for ZATCA `InvoiceHash`)
- **`jsonschema`** (Draft 2020-12 schema check for MyInvois JSON)

### Option B — Test Instantly via API (Free `$0` Demo + `$5` Free Credit)
First test the zero-argument `$0` demo run:
```bash
curl -sS -X POST "https://aditya-mulawarman--mena-asean-einvoice-validator.apify.actor/validate" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{}' | jq .
```

Then run all 10 buggy samples using the included script:
```bash
export APIFY_TOKEN="your_apify_token"
bash test_samples.sh
```
*(Optional hosted engine: [MENA & ASEAN E-Invoice Validator on Apify](https://apify.com/aditya.mulawarman/mena-asean-einvoice-validator) — `$0.012/invoice`, `$5` free credit = ~415 invoices, `$0` for demo & unparseable inputs, 100% offline/zero-retention. Also works as a remote MCP server via `https://mcp.apify.com?tools=aditya.mulawarman/mena-asean-einvoice-validator`.)*

---

## License
Licensed under **Apache-2.0**. All payloads are synthetic test data.
