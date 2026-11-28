# 微服务 MR 配置

## 配置文件位置

创建 `~/.git-mr-config.json` 配置文件来管理各微服务的评审人和合并人。

## 配置模板

```json
{
  "default_target_branch": "master",
  "default_reviewer": "默认评审人工号",
  "default_assignee": "默认合并人工号",
  "default_org": "默认组织名",
  "default_product": "默认产品名",
  "services": {
    "服务名": {
      "org": "组织名",
      "product": "产品名",
      "reviewers": ["评审人1", "评审人2"],
      "assignees": ["合并人1"]
    }
  }
}
```

## 实际配置示例

```json
{
  "default_target_branch": "master",
  "default_reviewer": "s00123456",
  "default_assignee": "s00123456",
  "default_org": "GTS_ITS",
  "default_product": "iDRP",
  "services": {
    "DeviceManagementService": {
      "org": "GTS_ITS",
      "product": "iDRP",
      "reviewers": ["s00123456", "h00234567", "x00345678"],
      "assignees": ["s00123456", "h00234567"]
    }
  }
}
```

## 字段说明

| 字段 | 说明 | 必填 |
|------|------|------|
| `default_target_branch` | 默认目标分支 | 否 |
| `default_reviewer` | 默认评审人工号 | 否 |
| `default_assignee` | 默认合并人工号 | 否 |
| `default_org` | 默认组织名（如 GTS_ITS） | 是 |
| `default_product` | 默认产品名（如 iDRP） | 是 |
| `services` | 各微服务的配置 | 是 |
| `services[*].org` | 服务对应的组织名 | 否（优先取服务配置） |
| `services[*].product` | 服务对应的产品名 | 否（优先取服务配置） |
| `services[*].reviewers` | 评审人列表 | 是 |
| `services[*].assignees` | 合并人列表 | 是 |

## 仓库类型判断

### URL 规律

- **个人仓**：包含工号（1个字母+8位数字），如 `x00345678`
  - 示例：`https://codehub-dg-g.huawei.com/x00345678/DeviceManagementService.git`
- **主库**：包含组织名/产品名，如 `GTS_ITS/iDRP`
  - 示例：`https://codehub-dg-g.huawei.com/GTS_ITS/iDRP/DeviceManagementService.git`

### 判断逻辑

1. 从 `git remote -v` 获取 origin 仓库 URL
2. 检查 URL 中是否包含工号格式（字母+8位数字）
3. 如果是个人仓，拼接主库地址：`https://codehub-dg-g.huawei.com/{org}/{product}/{服务名}.git`
4. 使用 `-u` 参数指定主库地址创建 MR

## 自动读取逻辑

1. 从仓库 URL 提取服务名
2. 从配置中查找服务的 org/product
3. 如果服务未配置，使用 default_org/default_product
4. 拼接主库地址并创建 MR