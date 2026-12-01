(define-module (momesana packages telegram)
  #:use-module (guix packages)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix utils)
  #:use-module (guix build-system cargo)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (guix download)
  #:use-module (gnu packages)
  #:use-module (gnu packages kde-frameworks)
  #:use-module (gnu packages rust)
  #:use-module (gnu packages security-token)
  #:use-module ((gnu packages telegram) #:prefix upstream:)
  #:use-module (ice-9 match)
  #:export (telegram-desktop))

(define %telegram-version "7.4.7")

(define* (telegram-origin name url commit hash #:key (patches '()))
  (origin
    (method git-fetch)
    (uri (git-reference (url url) (commit commit)))
    (file-name (git-file-name (string-append name "-for-telegram-desktop")
                              %telegram-version))
    (patches patches)
    (sha256 (base32 hash))))

(define tlottie-source
  (let ((commit "92df98dc209bc39b1e567ec74a8c86a0af5239de"))
    (origin
      (method git-fetch)
      (uri (git-reference
            (url "https://github.com/dkaraush/tlottie")
            (commit commit)))
      (file-name (git-file-name "tlottie" (git-version "1.0.6" "0" commit)))
      (sha256
       (base32 "1s3i9qzgs79scs4dyrqj2m4clf9xp9yz3yldc7nyhby0zv4k5mjs")))))

(define %telegram-submodules
  `(("cmake"
     ,(telegram-origin
       "cmake-helpers" "https://github.com/desktop-app/cmake_helpers.git"
       "58ed1ba6c41f8ecd5965b130e3ba0eb4f1eb7fb9"
       "0c7frhix29g25awmkv85znvgr6iqnrbrhvnv49h5rvgxf58pb891"
       #:patches (search-patches "telegram-desktop-unbundle-cppgir.patch")))
    ("Telegram/codegen"
     ,(telegram-origin
       "codegen" "https://github.com/desktop-app/codegen.git"
       "0696d380eceb19c64faeb3948f958c6bad655d04"
       "10py05f7l76dh621s2w1kd4ijjn3iyak4nfy5a1gqgyqrr307lq6"))
    ("Telegram/lib_base"
     ,(telegram-origin
       "lib-base" "https://github.com/desktop-app/lib_base.git"
       "d3701cfd730f5463e441ec5bdc9ab78d0f0a6ef9"
       "1s54ryc3ilv449f4mvny6ayk85vv7b37blcklj02gnpb5h1w3jlv"))
    ("Telegram/lib_crl"
     ,(telegram-origin
       "lib-crl" "https://github.com/desktop-app/lib_crl.git"
       "de724667d7bdfbf906f78fc405af1ee9f7723d49"
       "089pn2sgcm6s8l1mx6hdn84v9mwdl66r469j0rg08pggv1jr56lr"))
    ("Telegram/lib_lottie"
     ,(telegram-origin
       "lib-lottie" "https://github.com/desktop-app/lib_lottie.git"
       "4b1e7c89e79aaae3ffd010acbf93d40cb38b067f"
       "1ivpv1m2i1qfhdm94nr45iw9qms0bngv9s62am7vq3r66cp78w9g"))
    ("Telegram/lib_qr"
     ,(telegram-origin
       "lib-qr" "https://github.com/desktop-app/lib_qr.git"
       "6fdf60461444ba150e13ac36009c0ffce72c4c83"
       "1i5n3qvjkf4nv8k75cc0a71xyvpklc4nzg4k2zsfr2pxk0cy7hkw"))
    ("Telegram/lib_rpl"
     ,(telegram-origin
       "lib-rpl" "https://github.com/desktop-app/lib_rpl.git"
       "11b92f816e99bbe085641a61a6db917e49bdd22c"
       "1gissxgbahykdcqcjqmsvxpjl0jxpyfkdq1i7v3pkzqa0h2r0sgk"))
    ("Telegram/lib_spellcheck"
     ,(telegram-origin
       "lib-spellcheck" "https://github.com/desktop-app/lib_spellcheck.git"
       "05f135f23546fc0ffa9453e39782463a3607c2b2"
       "177adk4h4rwqlz4j978plln2mfrw10m7d7pjxx2dbmgmxf3rg4p4"))
    ("Telegram/lib_storage"
     ,(telegram-origin
       "lib-storage" "https://github.com/desktop-app/lib_storage.git"
       "2711d80b90b662434be744017313ef3b9377f8b2"
       "0wj3iciirwzxarlx9ywdyriknndxj4744w70wv8n8dlaga5jyl9d"))
    ("Telegram/lib_tl"
     ,(telegram-origin
       "lib-tl" "https://github.com/desktop-app/lib_tl.git"
       "29746d31247c915a9ec870241399a9d103c39f87"
       "0hzxg53hcff0xbckxnxwpsh2qdlwm3gj1gm1i6wbz9ac3pavk64y"
       #:patches (search-patches "lib-tl-for-telegram-memcpy.patch")))
    ("Telegram/lib_translate"
     ,(telegram-origin
       "lib-translate" "https://github.com/desktop-app/lib_translate"
       "b23983df9dd87b6993afdcefb48daf890beb545e"
       "13wwq88wiwb27alisfi55aiifq0s7fbq9mnpj81hby24njfh313v"))
    ("Telegram/lib_ui"
     ,(telegram-origin
       "lib-ui" "https://github.com/desktop-app/lib_ui.git"
       "b635328ff739f38c495601b5fc5e03688210143d"
       "1qidaccas4jhnshgaf5v5rrayfdbh67irzlvbqn34v4iji2d5f5w"
       #:patches (list (local-file "lib-ui-qt-6.9-compat.patch"))))
    ("Telegram/lib_webrtc"
     ,(telegram-origin
       "lib-webrtc" "https://github.com/desktop-app/lib_webrtc.git"
       "a22c87ddb80ebf6235b3c139448be6f364908a20"
       "18iighwjwdv6aqbp7gii07ij3valhngrdp5yzxl2s2g4na5163dw"))
    ("Telegram/lib_webview"
     ,(telegram-origin
       "lib-webview" "https://github.com/desktop-app/lib_webview.git"
       "ca76a520777531bdb1c935fcc3e1fb469b54b0ed"
       "1jdw5iq22594j31l7h5rcv8rnbfy9mfkvwphzvp58wczrj66i1gg"))
    ("Telegram/ThirdParty/cld3"
     ,(telegram-origin
       "cld3" "https://github.com/google/cld3.git"
       "b48dc46512566f5a2d41118c8c1116c4f96dc661"
       "0ayrrhfdwrf4260h9fsirkhhfrcvc3qqnh6h9wj3ixij2lq0wwqb"))
    ("Telegram/ThirdParty/cmark-gfm"
     ,(telegram-origin
       "cmark-gfm" "https://github.com/desktop-app/cmark-gfm.git"
       "d7d4a24a9ebfa7581994ea6df0297662bfeaf413"
       "1xil7lq50qvz623r8v3d92iggb871j9wsc3s7z6v4x7nrn3x8mg0"))
    ("Telegram/ThirdParty/libprisma"
     ,(telegram-origin
       "libprisma" "https://github.com/desktop-app/libprisma"
       "94640c63c20eacdf70e37e23198d9ab53c802ebd"
       "0vjrrh43c8wa38bal283vdyik36b12sjwb3bqcrby3gv2rirf9hp"))
    ("Telegram/ThirdParty/MicroTeX"
     ,(telegram-origin
       "microtex" "https://github.com/desktop-app/MicroTeX.git"
       "6d0b5c8e26d7958fe15a422a2a76005d9d99225b"
       "11bw9gdd5anfs4hp3hgfbvy0a92207ll1l7z2m66gn92vq3d9hpk"))
    ("Telegram/ThirdParty/nova-safe"
     ,(telegram-origin
       "nova-safe" "https://github.com/TelegramMessenger/nova-safe.git"
       "a0d05eaabffd719627c9e7304604d60af04acb32"
       "05v42pa34v49pjn0xjiwnmkyr5nf8zd9jm25jdfbn2dlhh6xbrfy"))
    ("Telegram/ThirdParty/tgcalls"
     ,(telegram-origin
       "tgcalls" "https://github.com/TelegramMessenger/tgcalls.git"
       "f0bffbb7ba91a4b95136f9bd9354d3eae9226b7a"
       "1y697ygwj14v6j1v6ax00yxvh458k8s7wxyp8b27q0wqwrsq0vk5"))
    ("Telegram/ThirdParty/TooManyCooks"
     ,(telegram-origin
       "toomanycooks" "https://github.com/tzcnt/TooManyCooks.git"
       "b86af81982860c96295a7e95e4c60cb335615cef"
       "1lpmddx0plhl2g3h86lbv184iaf38gsyjkd1bczv7q9xq4fclppr"))
    ("Telegram/ThirdParty/twidget"
     ,(telegram-origin
       "twidget" "https://github.com/TelegramMessenger/twidget.git"
       "949af67bde68476b57759fb3defd3ff9a6827bcd"
       "0qi8piqppl57xcqq9jzz8b4hpiwvid5mjalj5sn6l2sbmynlv3f2"))
    ("Telegram/ThirdParty/widget-sandbox"
     ,(telegram-origin
       "widget-sandbox" "https://github.com/TelegramMessenger/widget-sandbox.git"
       "e0b6a039729b2cdd2fc8a12aa013d9c367801c79"
       "0wyhbamb46qqabydq4jals08a9k1zbp1gs4nlsh6gixw57d01pqx"))
    ;; A submodule of widget-sandbox.
    ("Telegram/ThirdParty/widget-sandbox/packages/ios/Sources/CQuickJS/quickjs"
     ,(telegram-origin
       "quickjs" "https://github.com/TelegramMessenger/quickjs.git"
       "fbc91d85432b967d5ad112308e6c752f7b5a9417"
       "17q72gk74kqhqm9srnw0676mq8iay74fjmsbbm7sirhp9ggg08zb"))
    ("Telegram/ThirdParty/zxcvbn"
     ,(telegram-origin
       "zxcvbn" "https://github.com/tsyrogit/zxcvbn-c.git"
       "ab51000506afc1a450557a3608646bc04ba951fa"
       "035jgrjvn6lhcii7yxh2a6wyz9y8il81pwz3i7zp10jz6dqv2nvd"))))

(define wallet-engine-source
  (let ((commit "e59e0d89d7ee90c388bf36e3334c5b276f396697"))
    (origin
      (method git-fetch)
      (uri (git-reference
            (url "https://github.com/i582/wallet-engine")
            (commit commit)))
      (file-name (git-file-name "wallet-engine" (git-version "0.0.7" "0" commit)))
      (sha256
       (base32 "07l7qssdfgvrqaym1ivyl4mykn19qw9z1r655yfl14d3h3nmcvzg")))))

(define uniffi-bindgen-cpp
  (package
    (name "uniffi-bindgen-cpp")
    (version "0.9.0")
    (source wallet-engine-source)
    (build-system cargo-build-system)
    (arguments
     (list
      #:install-source? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'chdir
            (lambda _
              (chdir "bindgen/cpp")))
          (replace 'install
            (lambda _
              (invoke "cargo" "install" "--offline" "--no-track"
                      "--path" "bindgen" "--root" #$output))))))
    (inputs (cargo-inputs 'uniffi-bindgen-cpp
                          #:module '(momesana packages rust-crates)))
    (home-page "https://github.com/NordSecurity/uniffi-bindgen-cpp")
    (synopsis "C++ bindings generator for UniFFI")
    (description
     "uniffi-bindgen-cpp generates C++ bindings for Rust libraries that use
UniFFI.  This copy is the one vendored by wallet-engine.")
    (license license:mpl2.0)))

;; The Rust libraries of Telegram Desktop, built like upstream's Linux build
;; does: one crate re-exporting tlottie and wallet-engine, so that a single
;; copy of the Rust standard library ends up in the binary.
(define tdesktop-rust
  (package
    (name "tdesktop-rust")
    (version %telegram-version)
    (source
     (origin
       (inherit wallet-engine-source)
       (patches
        (list (origin
                (method url-fetch)
                (uri (string-append
                      "https://raw.githubusercontent.com/desktop-app/patches/"
                      "b6ab1d68dcb0ddff1f03628c110efc24db123c87"
                      "/wallet-engine.patch"))
                (file-name "wallet-engine-for-telegram-desktop.patch")
                (sha256
                 (base32
                  "1zicpq7jyndhdbhbn179s04i6jyzx9awzj0kpa3dwmp0fwsdxp27")))))))
    (build-system cargo-build-system)
    (arguments
     (list
      #:rust rust-1.96
      #:install-source? #f
      #:tests? #f                     ; The umbrella crate has no tests
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'create-umbrella-crate
            (lambda _
              (let ((source (getcwd)))
                (chdir "..")
                (rename-file source "wallet-engine")
                (copy-recursively #$tlottie-source "tlottie")
                (mkdir-p "tdesktop_rust/src")
                (chdir "tdesktop_rust")
                (call-with-output-file "Cargo.toml"
                  (lambda (port)
                    (display "[package]
name = \"tdesktop_rust\"
version = \"0.1.0\"
edition = \"2024\"

[dependencies]
tlottie = { path = \"../tlottie\", features = [\"c-api\"] }
wallet-engine = { path = \"../wallet-engine\" }
" port)))
                (call-with-output-file "src/lib.rs"
                  (lambda (port)
                    (display "pub use ::tlottie;\npub use ::wallet_engine;\n"
                             port))))))
          (replace 'build
            (lambda _
              ;; wallet-engine asks for Rust 1.96.1.
              (invoke "cargo" "rustc" "--offline" "--lib" "--release"
                      "--ignore-rust-version"
                      "--crate-type" "staticlib" "--crate-type" "cdylib")))
          (delete 'package)
          (replace 'install
            (lambda _
              (let ((include (string-append #$output "/include")))
                (install-file "target/release/libtdesktop_rust.a"
                              (string-append #$output "/lib"))
                (install-file "../tlottie/include/tlottie.h"
                              (string-append include "/tlottie"))
                (invoke "uniffi-bindgen-cpp" "--library"
                        "--out-dir" (string-append include "/wallet_engine")
                        "target/release/libtdesktop_rust.so")))))))
    (native-inputs (list uniffi-bindgen-cpp))
    (inputs (cargo-inputs 'tdesktop-rust
                          #:module '(momesana packages rust-crates)))
    (home-page "https://github.com/telegramdesktop/tdesktop")
    (synopsis "Rust libraries of Telegram Desktop")
    (description
     "This package combines tlottie, a Lottie renderer, and wallet-engine,
the TON wallet core, into the single static library Telegram Desktop links,
along with their C and C++ interfaces.")
    (license (list license:expat license:asl2.0))))

;; The Rust library of TelegramWidgetHelper, which upstream builds with cargo
;; from within CMake: twidget's helper with the Nova JavaScript engine from
;; nova-safe and crates from widget-sandbox, found by relative paths.
(define (telegram-submodule path)
  (match (assoc-ref %telegram-submodules path)
    ((origin) origin)))

(define telegram-widget-helper-rust
  (package
    (name "telegram-widget-helper-rust")
    (version %telegram-version)
    (source (telegram-submodule "Telegram/ThirdParty/twidget"))
    (build-system cargo-build-system)
    (arguments
     (list
      #:rust rust-1.96
      #:install-source? #f
      #:tests? #f
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'add-sibling-sources
            (lambda _
              (let ((source (getcwd)))
                (chdir "..")
                (rename-file source "twidget")
                (copy-recursively
                 #$(telegram-submodule "Telegram/ThirdParty/nova-safe")
                 "nova-safe")
                (copy-recursively
                 #$(telegram-submodule "Telegram/ThirdParty/widget-sandbox")
                 "widget-sandbox")
                (for-each make-file-writable (find-files "."))
                (chdir "twidget/rust"))))
          (replace 'build
            ;; As build_widget_helper_rust.cmake does.
            (lambda _
              (invoke "cargo" "rustc" "--offline" "--release"
                      "--package" "twidget_helper_ffi" "--lib"
                      "--crate-type" "staticlib"
                      "--config" "profile.release.overflow-checks=true"
                      "--config" "profile.release.lto=true")))
          (delete 'package)
          (replace 'install
            (lambda _
              (install-file "target/release/libtwidget_helper_ffi.a"
                            (string-append #$output "/lib"))
              (copy-recursively "crates/helper_ffi/include"
                                (string-append #$output "/include")))))))
    (inputs (cargo-inputs 'telegram-widget-helper-rust
                          #:module '(momesana packages rust-crates)))
    (home-page "https://github.com/TelegramMessenger/twidget")
    (synopsis "Rust library of Telegram Desktop's widget helper")
    (description
     "This package provides the static library that TelegramWidgetHelper,
the sandboxed process rendering Telegram widgets, links: twidget's helper
with the Nova JavaScript engine.")
    ;; twidget is BSD-3, nova-safe MPL 2.0 with MIT, Apache 2.0 and Unicode
    ;; code vendored.  widget-sandbox, whose crates it links too, states no
    ;; license.
    (license (list license:bsd-3 license:mpl2.0 license:expat
                   license:asl2.0 license:unicode))))

;; LibRaw recognises some headerless camera files by their size alone,
;; so kimageformats' RAW plugin claims any image of such a size and
;; Telegram shows it as noise.  Telegram passes images without a file
;; name, which makes Qt guess the format from the content.
(define kimageformats-without-raw
  (package
    (inherit kimageformats)
    (inputs (modify-inputs (package-inputs kimageformats)
              (delete "libraw")))))

(define telegram-desktop
  (package
    (inherit upstream:telegram-desktop)
    (version %telegram-version)
    (source
     (origin
       (inherit (package-source upstream:telegram-desktop))
       (uri (git-reference
             (url "https://github.com/telegramdesktop/tdesktop.git")
             (commit (string-append "v" version))))
       (file-name (git-file-name "telegram-desktop" version))
       (sha256
        (base32 "16l8hapcr320l0zv3zq4mn8cf3c76d3ixza5qz81sk9xl71jaw28"))))
    (arguments
     (substitute-keyword-arguments
         (package-arguments upstream:telegram-desktop)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-after 'unpack-additional-sources 'use-widget-helper-rust
              ;; Link the prebuilt library instead of running cargo.
              (lambda _
                (call-with-output-file
                    "Telegram/cmake/lib_widget_helper_rust.cmake"
                  (lambda (port)
                    (format port "\
add_library(lib_widget_helper_rust_static STATIC IMPORTED GLOBAL)
set_target_properties(lib_widget_helper_rust_static PROPERTIES
    IMPORTED_LOCATION ~a/lib/libtwidget_helper_ffi.a)
add_library(lib_widget_helper_rust INTERFACE)
add_library(tdesktop::lib_widget_helper_rust ALIAS lib_widget_helper_rust)
target_link_libraries(lib_widget_helper_rust
    INTERFACE lib_widget_helper_rust_static ${CMAKE_DL_LIBS} m)
target_include_directories(lib_widget_helper_rust
    INTERFACE ~a/include)
"
                            #$telegram-widget-helper-rust
                            #$telegram-widget-helper-rust)))))
            (add-after 'qt-wrap 'unwrap-widget-helper
              ;; Telegram starts the sandboxed helper with only TZ set;
              ;; it needs neither Qt nor GTK, so drop their wrapper.
              (lambda _
                (with-directory-excursion
                    (string-append #$output "/libexec/TelegramDesktop")
                  (rename-file ".TelegramWidgetHelper-real"
                               "TelegramWidgetHelper"))))
            (replace 'unpack-additional-sources
              (lambda _
                (for-each make-file-writable (find-files "."))
                (for-each
                 (match-lambda
                   ((dst src)
                    (copy-recursively src dst)
                    (for-each make-file-writable (find-files dst))))
                 '#$(map (match-lambda
                           ((dst src) #~(#$dst #$src)))
                         %telegram-submodules))))))))
    (inputs
     (modify-inputs (package-inputs upstream:telegram-desktop)
       (delete "rlottie-for-telegram-desktop")
       (replace "kimageformats" kimageformats-without-raw)
       (append libfido2 tdesktop-rust telegram-widget-helper-rust)))))
