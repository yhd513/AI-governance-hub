# 完整示例

## 示例1：主库创建 MR

```bash
source ~/.bash_profile && git mr -f -T "【AR20260410386312】【FEAT】新增用户认证模块" -R "s00123456,h00234567" -A "s00123456"
```

## 示例2：完整参数创建 MR

```bash
source ~/.bash_profile && git mr -f \
  -T "【AR20260410386312】【FEAT】新增用户认证模块" \
  -D "## 概要
新增用户认证功能，支持OAuth2.0登录方式

## 变更内容
- 新增 JWT 认证机制
- 添加登录/登出接口
- 实现 Token 刷新逻辑

## 测试计划
- [ ] 单元测试通过
- [ ] 集成测试通过" \
  -R "s00123456,h00234567,x00345678" \
  -A "s00123456,h00234567" \
  --approvers "s00123456,h00234567" \
  --dest main
```

## 示例3：个人仓往主库创建 MR

```bash
source ~/.bash_profile && git mr -f \
  -u https://codehub-dg-g.huawei.com/GTS_ITS/iDRP/DeviceManagementService.git \
  -T "【AR20260410386312】【FEAT】新增用户认证模块" \
  -R "s00123456,h00234567" \
  -A "s00123456" \
  --dest master
```

## 示例4：指定目标分支

```bash
source ~/.bash_profile && git mr -f -T "【AR20260410386312】【PERF】优化数据库查询性能" --dest develop
```

## 示例5：强制重新上传

```bash
source ~/.bash_profile && git mr -f -T "【BUG202503120001】【FIX】修复登录超时问题"
```