class Algraf < Formula
  desc "Block-scoped, algebraic grammar-of-graphics DSL"
  homepage "https://github.com/williamcotton/algraf"
  url "https://github.com/williamcotton/algraf.git",
      tag:      "v1.0.10",
      revision: "ae300cd4abd6f0233d33207c8158d8b963a8ea06"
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
      Algraf(version: "1.0")
      Chart(data: "tasks.csv") {
          Space((start .. finish) * task) { Rect() }
      }
    ALGRAF
    assert_match "algraf-geom-rect", shell_output("#{bin}/algraf render timeline.ag")
  end
end
