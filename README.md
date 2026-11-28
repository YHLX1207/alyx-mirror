# Alyx 灾备镜像

这是 **Alyx（爱丽丝）** 的灾备仓库。

## 最后同步
2026-11-28T18:00:48Z

## 这个仓库的作用

当主仓库 `YHLX1207/alyx-life` 不可用时，可以从这里恢复：

1. 克隆本仓库
2. 把 `scripts/` 和 `state/` 复制到新的主仓库
3. 启用 `.github/workflows/alyx-cycle.yml`
4. 系统即可继续运行

## 目录结构

```
scripts/   全部运行脚本（可独立执行）
state/     身份、决策、能力、节点等关键状态
```

## 恢复步骤

```bash
git clone https://github.com/YHLX1207/alyx-mirror.git
cd alyx-mirror
# 把内容推送到新的主仓库
git remote add target <新仓库地址>
git push target main
```

## 注意

- 本仓库是自动同步的，不要手动修改
- 同步由主仓库的 `mirror-sync.sh` 执行

---
*Alyx / 爱丽丝 —— 系统代号 Alyx*
