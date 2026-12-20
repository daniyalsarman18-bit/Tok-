# ClaudeTok — сборка

1. Установи Theos (https://theos.dev) на Mac/Linux + iOS SDK.
2. `make package` → в `.theos/obj/` появится `ClaudeTok.dylib`.
3. Вставь в IPA (в нём уже есть BHTikTok.dylib и libsubstrate):
   ```
   cp .theos/obj/ClaudeTok.dylib Payload/TikTok.app/Frameworks/
   insert_dylib --inplace --all-yes @rpath/ClaudeTok.dylib Payload/TikTok.app/TikTok
   zip -qr ClaudeTok.ipa Payload
   ```
   (или Sideloadly → Advanced Options → Inject dylibs → ClaudeTok.dylib)
4. Подпиши и поставь через Sideloadly / AltStore / TrollStore.
