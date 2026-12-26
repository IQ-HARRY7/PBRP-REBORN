# PBRP Theme Layer (FoxUiEngine / Android 16)

This directory holds PBRP's authentic UI/UX theme XMLs ported from
`PitchBlackRecoveryProject/android_bootable_recovery` (`android-14.0` @
`4ea56986534da92b29c73ea1907e10e3c0d5ef50`) and adapted to OrangeFox `fox_16.0`'s
**FoxUiEngine (`libfoxui`)**.

## Critical Android 16 / FoxUiEngine Compatibility Fixes Applied

1. **Include syntax (`gui/pages.cpp:1269`)**: FoxUiEngine reads
   `<xml name="/twres/..."/>`, NOT legacy TWRP `<xmlfile name="..."/>`.
   `portrait_hdpi/ui.xml` has been migrated to `<xml name="/twres/portrait.xml"/>`
   and `<xml name="/twres/extras.xml"/>`.
2. **Valid XML 1.0**: Original `android-14.0` theme XMLs placed `<description>`
   before `<?xml version="1.0"?>`, left `&` unescaped, and had a mismatched tag
   in `languages/en.xml`. All XMLs stored here are sanitized and strictly verified
   with `xml.etree.ElementTree`.
3. **Branding**: Splash title, UI title, strings, and headers remain strictly
   PitchBlack Recovery Project (fixing the legacy typo `Profeject` → `Project`).
   Original `TeamWin & PBRP` / `@AlexBesida` / `Reza Adi` credits are preserved.
4. **Binary image/font assets**: The 161 PNG icons and 7 TTF fonts from
   `android_bootable_recovery/gui/theme/` are fetched directly from the pinned
   upstream `android-14.0` commit by `scripts/pbrp_sync.sh` rather than duplicated
   as large binaries in Git. `common/fonts/OFL.txt` is retained here for license
   traceability.
