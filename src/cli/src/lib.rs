//! qtcloud-docs-cli 的库面：bin（`qtcloud-docs`）与反向依赖方（qtfounder 的
//! `audit` 体检合并器）共用这一份。命令面、JSON 形与退出码见 `docs` 模块。

pub mod core;
pub mod docs;
