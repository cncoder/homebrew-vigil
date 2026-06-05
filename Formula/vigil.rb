class Vigil < Formula
  desc "Keep your Mac awake with the lid closed so long-running CLI tasks survive"
  homepage "https://github.com/cncoder/vigil"
  url "https://github.com/cncoder/vigil/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "03de80f3c5a04307a26259f359c5fe453f8874eca28f01f5dce4d420324570e4"
  license "MIT"

  # macOS only: relies on system pmset / ioreg. No external deps.
  depends_on :macos

  def install
    # Multi-file bash tool -> libexec layout. lib/*.sh + the real script live
    # under libexec; a thin shim on PATH injects VIGIL_LIB_DIR and execs it.
    (libexec/"vigil/lib").install Dir["lib/*.sh"]
    (libexec/"vigil/bin").install "bin/vigil" => "vigil-real"
    (libexec/"vigil/alfred").install Dir["alfred/*"] if Dir.exist?("alfred")
    (libexec/"vigil/sudoers").install Dir["sudoers/*"] if Dir.exist?("sudoers")
    (libexec/"vigil").install "install.sh", "uninstall.sh"

    (bin/"vigil").write <<~EOS
      #!/usr/bin/env bash
      export VIGIL_LIB_DIR="#{opt_libexec}/vigil/lib"
      export VIGIL_LIBEXEC_DIR="#{opt_libexec}/vigil"
      exec "#{opt_libexec}/vigil/bin/vigil-real" "$@"
    EOS
    chmod 0755, bin/"vigil"
  end

  def caveats
    <<~EOS
      vigil is installed. Two optional post-install steps unlock full power:

        1. Passwordless pmset (so Alfred / `vigil on` never prompts):
             vigil install --sudoers
           Writes a 3-line scoped rule to /etc/sudoers.d/vigil-pmset.

        2. Alfred workflow (Powerpack required):
             vigil install --alfred

      Quick start:
        vigil run -- claude     # keep awake only while this command runs
        vigil on 2h             # global toggle, auto-revert after 2 hours
        vigil status

      Note: closing the lid keeps the CPU running but blocks airflow — the Mac
      will get warm. Prefer AC power for long unattended sessions.
    EOS
  end

  test do
    assert_match "vigil #{version}", shell_output("#{bin}/vigil --version")
    assert_match "防休眠", shell_output("#{bin}/vigil --help")
  end
end
