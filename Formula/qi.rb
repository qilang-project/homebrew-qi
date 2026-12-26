# Homebrew Formula —— 奇语言 (qilang)
#
# 用法：
#   brew install --formula ./qi.rb          # 本地直接装
#   # 或建 tap 后：brew tap qilang-project/qi && brew install qi
#
# 说明：release 包是「原生二进制 + 静态 runtime」，解压即用。
#   编译产物零运行时依赖；qi 自身编译代码时需系统 clang（macOS 自带 Xcode CLT）。
#
# 每次发新版：跑 qi-installer/scripts/更新安装清单.sh <tag> 自动刷版本号与 sha256。
class Qi < Formula
  desc "奇语言 —— 100% 中文关键字的原生编译语言（LLVM 后端，AI 原语内置）"
  homepage "https://github.com/qilang-project/qi"
  version "2026.12.26-5"
  license :cannot_represent # MITNC-1.0 (https://github.com/the-shop/mitnc)

  on_macos do
    on_arm do
      url "https://github.com/qilang-project/qi/releases/download/2026.12.26-5/qi-2026.12.26-5-macos-arm64.tar.gz"
      sha256 "5db3eda7c0f3804ff83e52125d3f3d140ab06e68195351fd511e7a31dc803eaa"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/qilang-project/qi/releases/download/2026.12.26-5/qi-2026.12.26-5-linux-x64.tar.gz"
      sha256 "c3f2c1b40a9ca3e93696acacd556ffe2d8a77c7e85b024c064a6fe169f41b4a8"
    end
  end

  def install
    # release 包布局：bin/qi + lib/qi/（libqi_runtime.a + 捆绑动态库）
    # 装到 Homebrew prefix 后 bin 与 lib 同级，qi 按 <prefix>/lib/qi 自动找运行时库
    bin.install "bin/qi"
    bin.install "bin/qipkg" if File.exist?("bin/qipkg")
    bin.install_symlink "qi" => "奇"
    (lib/"qi").install Dir["lib/qi/*"]
    if OS.mac?
      # Homebrew 安装后会自动改写 lib/qi/*.dylib 的 LC_ID_DYLIB 并改为 ad-hoc 签名；
      # 若 bin/qi 保留 Developer ID + Hardened Runtime，dyld 会因 Team ID 不一致拒载 dylib。
      # 在 Homebrew 前缀内统一 ad-hoc 签名可避免 Team ID 冲突（.pkg 安装包仍保留完整公证签名）。
      system "codesign", "--force", "--sign", "-", bin/"qi"
      system "codesign", "--force", "--sign", "-", bin/"qipkg" if (bin/"qipkg").exist?
    end
  end

  def caveats
    <<~EOS
      qi 编译代码时需要系统 clang 做链接：
        macOS：xcode-select --install
      编译产物（qi compile 出的可执行文件）零运行时依赖，可独立分发。
    EOS
  end

  test do
    (testpath/"你好.qi").write <<~QI
      包 主程序;
      导入 标准库.输入输出 作为 IO;
      函数 入口() { IO.打印行("brew ok"); }
    QI
    assert_match "brew ok", shell_output("#{bin}/qi run #{testpath}/你好.qi")
    assert_match "brew ok", shell_output("#{bin}/奇 运行 #{testpath}/你好.qi")
  end
end
