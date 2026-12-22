class Algraf < Formula
  desc "Block-scoped, algebraic grammar-of-graphics DSL"
  homepage "https://github.com/williamcotton/algraf"
  url "https://github.com/williamcotton/algraf.git",
      tag:      "v1.4.21",
      revision: "ddc93d17e9b84f0ff4046d6f4704de9c0d15a28f"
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
    results = JSON.parse(shell_output("#{bin}/algraf describe --search 'pie charts on a map' --limit 1 --json"))
    assert_equal "examples.election", results.fetch("items").first.fetch("id")

    system bin/"algraf", "describe", "examples.treemap", "--write", "treemap"
    trace = JSON.parse(shell_output("#{bin}/algraf explain treemap/treemap.ag --cell cells:2 --json"))
    cell = trace.fetch("partitions").fetch("cells").first
    assert_equal [2], cell.fetch("inputRows")
    assert_in_delta 0.4, cell.fetch("areaFraction"), 1e-12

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
