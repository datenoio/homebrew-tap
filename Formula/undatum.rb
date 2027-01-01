# Homebrew formula for the datenoio tap (https://github.com/datenoio/homebrew-tap),
# rendered on release from packaging/homebrew/undatum.rb.in in datenoio/undatum by
# scripts/render_homebrew_formula.py, which fills in the sdist URL and checksum; Homebrew
# reads the version from the URL.
#
# undatum depends on DuckDB and Apache Arrow, which are impractical to build from
# source, so the formula installs the released source distribution and the wheels of its
# dependencies into a private virtualenv instead of listing every dependency as a
# resource (fine for a tap, not for homebrew-core).
class Undatum < Formula
  include Language::Python::Virtualenv

  desc "Convert, inspect, validate and transform data files"
  homepage "https://github.com/datenoio/undatum"
  url "https://files.pythonhosted.org/packages/f4/8c/65b2c58bd1333d47725e1312a3d0177f171331aaa5af023702eadd506e60/undatum-2.1.1.tar.gz"
  sha256 "b3737da12a9ce7c1f4ab4e3e21d62a417e2676cf2ce9f11d7ebbc9bc1af2b701"
  license "MIT"

  depends_on "python@3.13"

  # The dependencies are prebuilt wheels: an absolute install name may not fit in the Mach-O
  # header of some of them, so their @rpath names stay as they are.
  preserve_rpath

  def install
    python3 = formula_opt_bin("python@3.13")/"python3.13"
    # Without system site-packages: packages installed into Homebrew's Python must not leak in.
    virtualenv_create(libexec, python3, system_site_packages: false)
    system python3, "-m", "pip", "--python=#{libexec}/bin/python", "install", "--no-cache-dir", buildpath
    bin.install_symlink libexec/"bin/undatum"
    generate_completions_from_executable(bin/"undatum", shell_parameter_format: :typer,
                                                        shells:                 [:bash, :zsh, :fish])
  end

  test do
    assert_match "undatum #{version}", shell_output("#{bin}/undatum --version")
    (testpath/"data.csv").write "id,city\n1,Berlin\n2,Paris\n"
    assert_equal "2", shell_output("#{bin}/undatum count #{testpath}/data.csv").strip
  end
end
