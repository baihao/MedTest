// MedTest Mock Server 配置示例
// 复制此文件为 config.js 并根据需要修改配置

module.exports = {
  // HTTP服务器端口
  HTTP_SERVER_PORT: process.env.HTTP_SERVER_PORT || 3000,
  
  // JWT密钥（生产环境请使用强密钥）
  SECRET_KEY: process.env.SECRET_KEY || 'your-secret-key-change-in-production',
  
  // OCR处理器配置
  OCR_PROCESSOR_DELAY: process.env.OCR_PROCESSOR_DELAY || 30000,
  OCR_PROCESSOR_BATCH_SIZE: process.env.OCR_PROCESSOR_BATCH_SIZE || 5,
  AI_PROCESSOR_TIMEOUT: process.env.AI_PROCESSOR_TIMEOUT || 60000,
  
  // WebSocket服务器配置
  WS_SERVER_HEARTBEAT_INTERVAL: process.env.WS_SERVER_HEARTBEAT_INTERVAL || 60000,
  
  // 数据库配置（如果使用真实数据库）
  DATABASE: {
    host: process.env.DB_HOST || 'localhost',
    port: process.env.DB_PORT || 5432,
    database: process.env.DB_NAME || 'medtest',
    username: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || 'password'
  },
  
  // 日志配置
  LOGGING: {
    level: process.env.LOG_LEVEL || 'info',
    file: process.env.LOG_FILE || 'logs/app.log'
  }
}; 