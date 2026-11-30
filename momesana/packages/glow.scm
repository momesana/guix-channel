(define-module (momesana packages glow)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (guix gexp)
  #:use-module (guix build-system go)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages golang)
  #:use-module (gnu packages golang-build)
  #:use-module (gnu packages golang-xyz)
  #:use-module (momesana packages golang))

(define-public glow
  (package
    (name "glow")
    (version "3.0.0")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/charmbracelet/glow")
             (commit (string-append "v" version))))
       (file-name (git-file-name name version))
       (sha256
        (base32 "16qnax9gj9aq3m1xcnvpj6s2hnr0fj8fzccdwk951hzkyb0lj096"))))
    (build-system go-build-system)
    (arguments
     (list #:go go-1.27
           #:embed-files #~(list ".*\\.xml")
           #:import-path "charm.land/glow/v3"
           #:install-source? #f
           #:build-flags
           #~(list (string-append "-ldflags=-X main.Version=" #$version))
           #:phases
           #~(modify-phases %standard-phases
               ;; Go names the command after the last element of the import
               ;; path.
               (add-after 'install 'rename-binary
                 (lambda _
                   (rename-file (string-append #$output "/bin/v3")
                                (string-append #$output "/bin/glow"))))
               (add-after 'rename-binary 'install-man-page-and-completions
                 (lambda _
                   (let ((glow (string-append #$output "/bin/glow"))
                         (man1 (string-append #$output "/share/man/man1"))
                         (bash (string-append #$output
                                              "/share/bash-completion/completions"))
                         (zsh (string-append #$output
                                             "/share/zsh/site-functions"))
                         (fish (string-append #$output
                                              "/share/fish/vendor_completions.d")))
                     ;; glow reads its configuration at start-up.
                     (setenv "HOME" (getcwd))
                     (for-each mkdir-p (list man1 bash zsh fish))
                     (with-output-to-file (string-append man1 "/glow.1")
                       (lambda () (invoke glow "man")))
                     ;; It dates the page with the time of the build.
                     (substitute* (string-append man1 "/glow.1")
                       (("^(\\.TH GLOW 1 )\"[0-9-]+\"" _ head)
                        (string-append head "\"\"")))
                     (with-output-to-file (string-append bash "/glow")
                       (lambda () (invoke glow "completion" "bash")))
                     (with-output-to-file (string-append zsh "/_glow")
                       (lambda () (invoke glow "completion" "zsh")))
                     (with-output-to-file (string-append fish "/glow.fish")
                       (lambda () (invoke glow "completion" "fish")))))))))
    (inputs
     (list go-charm-land-bubbles-v2
           go-charm-land-bubbletea-v2
           go-charm-land-glamour-v2
           go-charm-land-lipgloss-v2
           go-github-com-atotto-clipboard
           go-github-com-caarlos0-env-v11
           go-github-com-charmbracelet-log
           go-github-com-charmbracelet-x-editor
           go-github-com-dustin-go-humanize
           go-github-com-fsnotify-fsnotify
           go-github-com-mitchellh-go-homedir
           go-github-com-muesli-gitcha
           go-github-com-muesli-go-app-paths
           go-github-com-muesli-mango-cobra
           go-github-com-muesli-reflow
           go-github-com-muesli-roff
           go-github-com-muesli-termenv
           go-github-com-sahilm-fuzzy
           go-github-com-spf13-cobra
           go-github-com-spf13-viper
           go-golang-org-x-sys
           go-golang-org-x-term
           go-golang-org-x-text
           go-mvdan-cc-sh-v3))
    (home-page "https://github.com/charmbracelet/glow")
    (synopsis "Render Markdown on the command line")
    (description
     "Glow renders Markdown files in the terminal, with a text interface for
browsing the Markdown files in a directory or Git repository.  It also reads
from standard input and fetches the README of GitHub and GitLab
repositories.")
    (license license:expat)))
