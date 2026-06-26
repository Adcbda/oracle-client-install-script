# 适用于Ubuntu24.04环境下的node-oracle客户端依赖库安装脚本


## 一键安装
```
sudo bash install-oracle-client-env.sh
```
## 测试连接
### 启动oracle数据库服务器
```
docker compose up -d 
```

### 测试连接
使用客户端测试连接
```
/opt/oracle/instantclient_19_31/sqlplus system/oracle@localhost:1521/XE
```


使用nodejs
```
node test-oracle.js
```

## 卸载客户端（注意这不会删除已经安装的依赖）
```
sudo bash uninstall.sh
```
