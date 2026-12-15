//! qtcloud-docs-cli：量潮文档工程命令行工具。
//!
//! 添加新功能三步：
//! 1. 在 `src/` 下新建模块（如 `feature.rs`），用 `mod` 声明
//! 2. 在 `CliCommand` 枚举里注册一个子命令分支
//! 3. 把该功能的依赖加回 `Cargo.toml`

use qtcloud_docs_cli::{core, docs};

use clap::{Parser, Subcommand};

#[derive(Parser)]
#[command(name = "qtcloud-docs", version, about = "量潮文档工程 CLI")]
struct Cli {
    #[command(subcommand)]
    command: Option<CliCommand>,
}

/// 子命令注册表：新功能在这里加一个枚举分支。
#[derive(Subcommand)]
enum CliCommand {
    /// 文档审计：表格、列表与密度三层；format 数格式元素再审计
    Docs(docs::DocsArgs),
}

fn main() {
    match Cli::parse().command {
        Some(CliCommand::Docs(args)) => match docs::run_docs(&args) {
            Ok(exit_code) => std::process::exit(exit_code),
            Err(message) => {
                eprintln!("{message}");
                std::process::exit(core::exit::USAGE);
            }
        },
        None => {
            println!("qtcloud-docs：暂无子命令。");
            println!("新功能在 src/ 下新增模块，并在 CliCommand 注册。");
        }
    }
}
