# Alyx 灾备镜像

最后同步: 2026-11-28T22:08:38Z

## 本仓库的作用

本仓库是 `YHLX1207/alyx-life` 的完整副本，可在主仓库不可用时接管运行。

## 自动接管机制

1. 哨兵 `alyx-sentinel` 每 30 分钟检查主仓库心跳
2. 连续 3 次（约 90 分钟）确认死亡后
3. **自动派发本仓库的 `alyx-cycle`**，无需人工介入

## 注意

- 本仓库由 `mirror-sync.sh` 自动同步，不要手动修改
- README 与主仓库一致，保证 `check-portable.sh` 等自检通过
- 恢复说明见 `START-HERE.md`

---
*Alyx / 爱丽丝 —— 系统代号 Alyx*
