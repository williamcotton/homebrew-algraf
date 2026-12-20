class Algraf < Formula
  desc "Block-scoped, algebraic grammar-of-graphics DSL"
  homepage "https://github.com/williamcotton/algraf"
  url "https://github.com/williamcotton/algraf.git",
      tag:      "v1.2.0",
      revision: "77baed38470e82c7694636f4c6645f64faa750f9"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/williamcotton/algraf.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/algraf-cli")
  end

  test do
    reported_version = shell_output("#{bin}/algraf --version").strip
    if head?
      assert_match(/^algraf /, reported_version)
      next
    end

    assert_equal "algraf #{version}", reported_version

    (testpath/"tasks.csv").write("task,start,finish\nLaunch,2026-05-25,2026-05-29\n")
    (testpath/"timeline.ag").write <<~ALGRAF
      Chart(data: "tasks.csv") {
          Space((start .. finish) * task) { Rect() }
      }
    ALGRAF
    assert_match "algraf-geom-rect", shell_output("#{bin}/algraf render timeline.ag")
    proof = JSON.parse(shell_output("#{bin}/algraf verify timeline.ag --require dimensions=2 --json"))
    assert_equal "proven", proof.fetch("status")
  end
end
