(define-module (momesana packages ansible)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix build-system pyproject)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages check)
  #:use-module (gnu packages libffi)
  #:use-module (gnu packages python-build)
  #:use-module (gnu packages python-crypto)
  #:use-module (gnu packages python-xyz)
  #:use-module (gnu packages serialization))

(define-public python-subprocess-tee
  (package
    (name "python-subprocess-tee")
    (version "0.4.2")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "subprocess_tee" version))
       (sha256
        (base32 "14358xqjl4mrm5lswbhdkkyz9qxy1bmg5jjav24716mf7bdb9cli"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      ;; They need enrich and molecule, which Guix lacks.
      #:test-flags #~(list "--ignore=test/test_rich.py"
                           "--deselect=test/test_func.py::test_molecule")
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'check 'set-shell
            (lambda _
              ;; Its default, /bin/sh, is missing in the build environment.
              (setenv "SHELL" (which "sh")))))))
    (native-inputs
     (list python-pytest python-setuptools python-setuptools-scm))
    (home-page "https://github.com/pycontribs/subprocess-tee")
    (synopsis "subprocess.run replacement that tees the output")
    (description
     "This package provides a replacement for Python's @code{subprocess.run}
that captures the output of a command and shows it at the same time, like
@command{tee}.")
    (license license:expat)))

(define-public python-ansible-compat
  (package
    (name "python-ansible-compat")
    (version "26.11.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "ansible_compat" version))
       (sha256
        (base32 "0jprpyyc0d0a4dkz1gmznn4j3pibn1rkbnsn1xxp57npv140lbnj"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      #:test-flags
      #~(list
         ;; Its addopts need pytest-instafail, which Guix lacks.
         "-o" "addopts="
         ;; These need the network (Ansible Galaxy, GitHub), uv, pip or a
         ;; read-only virtualenv.
         "--ignore=test/test_runtime_scan_path.py"
         "-k" (string-join
               '("not test_get_cache_dir_venv_ro_project_ro"
                 "test_prepare_environment_with_collections"
                 "test_prerun_reqs_v1" "test_prerun_reqs_v2"
                 "test_require_collection_install"
                 "test_install_collection_git"
                 "test_install_collection_from_disk"
                 "test_load_plugins" "test_runtime_exec_env")
               " and not "))
      #:phases
      #~(modify-phases %standard-phases
          (add-before 'build 'set-HOME
            (lambda _
              ;; Otherwise Ansible fails to create its config directory.
              (setenv "HOME" "/tmp"))))))
    (native-inputs
     (list python-pytest python-pytest-mock python-setuptools
           python-setuptools-scm))
    (propagated-inputs
     (list ansible-core python-jsonschema python-packaging python-pyyaml
           python-subprocess-tee))
    (home-page "https://github.com/ansible/ansible-compat")
    (synopsis "Compatibility layer for Ansible tools")
    (description
     "This package provides functions for tools that work with several
versions of Ansible: it finds the installed version, prepares collections and
roles, and loads Ansible's configuration.")
    (license license:expat)))

(define-public ansible-lint
  (package
    (name "ansible-lint")
    (version "26.11.1")
    (source
     (origin
       (method url-fetch)
       (uri (pypi-uri "ansible_lint" version))
       (sha256
        (base32 "0krdmpjwlwa0h4hgpwrqfcwyj26rs0196dpfv3qv97hydjnzqr22"))))
    (build-system pyproject-build-system)
    (arguments
     (list
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'relax-requirements
            (lambda _
              ;; ansible-lint does not use cryptography itself.
              (substitute* "pyproject.toml"
                (("\"cryptography>=[^\"]*\"") "\"cryptography\""))))
          (add-before 'build 'set-HOME
            (lambda _
              ;; Otherwise Ansible fails to create its config directory.
              (setenv "HOME" "/tmp")))
          (add-after 'wrap 'wrap-path
            (lambda _
              ;; It runs ansible, ansible-config and ansible-galaxy.
              (wrap-program (string-append #$output "/bin/ansible-lint")
                `("PATH" prefix
                  (,#$(file-append (this-package-input "ansible-core")
                                   "/bin"))))))
          ;; The test suite installs collections from Ansible Galaxy first
          ;; (tools/install-reqs.sh) and needs mypy and more.  Lint a good
          ;; and a bad playbook instead.
          (replace 'check
            (lambda* (#:key tests? #:allow-other-keys)
              (when tests?
                (let ((lint (string-append #$output "/bin/ansible-lint")))
                  (mkdir "smoke")
                  (with-directory-excursion "smoke"
                    (call-with-output-file "good.yml"
                      (lambda (port)
                        (display "---
- name: Good
  hosts: localhost
  tasks:
    - name: Say hello
      ansible.builtin.debug:
        msg: hello
" port)))
                    (call-with-output-file "bad.yml"
                      (lambda (port)
                        (display "---
- hosts: localhost
  tasks:
    - command: echo hello
" port)))
                    (invoke lint "--offline" "good.yml")
                    ;; 2: violations found.
                    (unless (= 2 (status:exit-val
                                  (system* lint "--offline" "bad.yml")))
                      (error "ansible-lint did not reject bad.yml"))))))))))
    (native-inputs
     (list python-setuptools python-setuptools-scm))
    (inputs
     (list bash-minimal))
    (propagated-inputs
     (list ansible-core
           python-ansible-compat
           python-black                 ;formats Jinja expressions
           python-cffi
           python-cryptography
           python-distro
           python-filelock
           python-jsonschema
           python-packaging
           python-pathspec
           python-pyyaml
           python-referencing
           python-ruamel.yaml
           python-subprocess-tee
           python-wcmatch
           python-yamllint))
    (home-page "https://github.com/ansible/ansible-lint")
    (synopsis "Linter for Ansible playbooks, roles and collections")
    (description
     "@command{ansible-lint} checks Ansible playbooks, roles and collections
for practices and behavior that could be improved, and validates module
arguments and files against their schemas.")
    (license license:gpl3+)))
