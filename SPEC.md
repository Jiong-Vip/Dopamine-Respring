# 注销 Respring 规格

- 包名 com.jiong.respring.tweak，CC 模块 com.jiong.respring.tweak.cc
- 注入 SpringBoard，Darwin 通知 com.jiong.respring.now 触发
- FBSystemService exitAndRelaunch:YES，1 秒未退出则 _exit(0) 兜底
- 不做完整重启、不碰应用注册/图标缓存
