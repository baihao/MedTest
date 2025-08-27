const axios = require('axios');
const WebSocket = require('ws');

// 配置
const BASE_URL = 'http://localhost:3000';
const WS_URL = 'ws://localhost:3000/ws';

// 测试数据
let authToken = '';
let testWorkspaceId = null;
let testLabReportId = null;
let testOcrDataId = null;

// 颜色输出
const colors = {
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  reset: '\x1b[0m'
};

const log = {
  success: (msg) => console.log(`${colors.green}✓ ${msg}${colors.reset}`),
  error: (msg) => console.log(`${colors.red}✗ ${msg}${colors.reset}`),
  info: (msg) => console.log(`${colors.blue}ℹ ${msg}${colors.reset}`),
  warn: (msg) => console.log(`${colors.yellow}⚠ ${msg}${colors.reset}`)
};

// HTTP请求工具
const api = axios.create({
  baseURL: BASE_URL,
  timeout: 10000
});

// 添加认证头
const setAuthHeader = (token) => {
  api.defaults.headers.common['Authorization'] = `Bearer ${token}`;
};

// 测试函数
const runTests = async () => {
  console.log('\n=== MedTest Mock Server API 测试 ===\n');

  try {
    // 1. 登录测试
    await testLogin();
    
    // 2. 工作空间测试
    await testWorkspaces();
    
    // 3. 实验室报告测试
    await testLabReports();
    
    // 4. 实验室报告项目测试
    await testLabReportItems();
    
    // 5. OCR数据测试
    await testOcrData();
    
    // 6. 健康检查测试
    await testHealthCheck();
    
    // 7. WebSocket测试
    await testWebSocket();
    
    log.success('所有测试完成！');
    
  } catch (error) {
    log.error(`测试失败: ${error.message}`);
    process.exit(1);
  }
};

// 1. 登录测试
const testLogin = async () => {
  log.info('测试登录API...');
  
  try {
    // 成功登录
    const loginResponse = await api.post('/login', {
      username: 'alice',
      password: 'mypassword'
    });
    
    if (loginResponse.data.token) {
      authToken = loginResponse.data.token;
      setAuthHeader(authToken);
      log.success('登录成功');
    } else {
      throw new Error('登录响应中没有token');
    }
    
    // 测试无效凭据
    try {
      await api.post('/login', {
        username: 'alice',
        password: 'wrongpassword'
      });
      throw new Error('应该返回401错误');
    } catch (error) {
      if (error.response && error.response.status === 401) {
        log.success('无效凭据测试通过');
      } else {
        throw error;
      }
    }
    
    // 测试缺少参数
    try {
      await api.post('/login', {
        username: 'alice'
      });
      throw new Error('应该返回400错误');
    } catch (error) {
      if (error.response && error.response.status === 400) {
        log.success('缺少参数测试通过');
      } else {
        throw error;
      }
    }
    
  } catch (error) {
    log.error(`登录测试失败: ${error.message}`);
    throw error;
  }
};

// 2. 工作空间测试
const testWorkspaces = async () => {
  log.info('测试工作空间API...');
  
  try {
    // 获取工作空间列表
    const listResponse = await api.get('/workspace/');
    log.success(`获取工作空间列表成功，共${listResponse.data.length}个`);
    
    // 创建新工作空间
    const createResponse = await api.post('/workspace/create', {
      name: '测试工作空间'
    });
    
    testWorkspaceId = createResponse.data.id;
    log.success(`创建工作空间成功，ID: ${testWorkspaceId}`);
    
    // 获取单个工作空间
    const getResponse = await api.get(`/workspace/${testWorkspaceId}`);
    if (getResponse.data.id === testWorkspaceId) {
      log.success('获取单个工作空间成功');
    }
    
    // 测试权限验证
    try {
      await api.get('/workspace/999');
      throw new Error('应该返回404错误');
    } catch (error) {
      if (error.response && error.response.status === 404) {
        log.success('权限验证测试通过');
      } else {
        throw error;
      }
    }
    
  } catch (error) {
    log.error(`工作空间测试失败: ${error.message}`);
    throw error;
  }
};

// 3. 实验室报告测试
const testLabReports = async () => {
  log.info('测试实验室报告API...');
  
  try {
    // 获取报告数量
    const countResponse = await api.get(`/labreport/count/${testWorkspaceId}`);
    log.success(`获取报告数量成功: ${countResponse.data.count}`);
    
    // 创建新报告
    const createResponse = await api.post('/labreport/', {
      patient: '李四',
      reportTime: new Date().toISOString(),
      doctor: '王医生',
      workspaceId: testWorkspaceId,
      items: [
        {
          itemName: '血红蛋白',
          result: '135',
          unit: 'g/L',
          referenceValue: '130-175'
        }
      ]
    });
    
    testLabReportId = createResponse.data.id;
    log.success(`创建实验室报告成功，ID: ${testLabReportId}`);
    
    // 获取报告详情
    const getResponse = await api.get(`/labreport/${testLabReportId}`);
    if (getResponse.data.id === testLabReportId) {
      log.success('获取报告详情成功');
    }
    
    // 更新报告
    const updateResponse = await api.put(`/labreport/${testLabReportId}`, {
      doctor: '张医生'
    });
    if (updateResponse.data.doctor === '张医生') {
      log.success('更新报告成功');
    }
    
    // 搜索报告
    const searchResponse = await api.post('/labreport/search', {
      workspaceId: testWorkspaceId,
      patients: ['李四'],
      itemNames: ['血红蛋白'],
      startDate: new Date(Date.now() - 86400000).toISOString().split('T')[0],
      endDate: new Date().toISOString().split('T')[0],
      page: 1,
      pageSize: 10
    });
    
    if (searchResponse.data.reports.length > 0) {
      log.success('搜索报告成功');
    }
    
    // 获取工作空间报告列表
    const listResponse = await api.get(`/labreport/workspace/${testWorkspaceId}`);
    log.success(`获取工作空间报告列表成功，共${listResponse.data.length}个`);
    
    // 分页获取报告
    const paginatedResponse = await api.get(`/labreport/workspace/${testWorkspaceId}/paginated?page=1&pageSize=5`);
    if (paginatedResponse.data.pagination) {
      log.success('分页获取报告成功');
    }
    
  } catch (error) {
    log.error(`实验室报告测试失败: ${error.message}`);
    throw error;
  }
};

// 4. 实验室报告项目测试
const testLabReportItems = async () => {
  log.info('测试实验室报告项目API...');
  
  try {
    // 获取报告项目
    const reportResponse = await api.get(`/labreport/${testLabReportId}`);
    const itemId = reportResponse.data.items[0].id;
    
    // 获取单个项目
    const getResponse = await api.get(`/labreportitem/${itemId}`);
    if (getResponse.data.success) {
      log.success('获取报告项目成功');
    }
    
    // 更新项目
    const updateResponse = await api.put(`/labreportitem/${itemId}`, {
      result: '140',
      unit: 'g/L'
    });
    
    if (updateResponse.data.success && updateResponse.data.data.result === '140') {
      log.success('更新报告项目成功');
    }
    
    // 删除项目
    const deleteResponse = await api.delete(`/labreportitem/${itemId}`);
    if (deleteResponse.data.success) {
      log.success('删除报告项目成功');
    }
    
  } catch (error) {
    log.error(`实验室报告项目测试失败: ${error.message}`);
    throw error;
  }
};

// 5. OCR数据测试
const testOcrData = async () => {
  log.info('测试OCR数据API...');
  
  try {
    // 批量上传OCR数据
    const uploadResponse = await api.post(`/ocrdata/batch/${testWorkspaceId}`, {
      ocrDataArray: [
        { reportImage: 'test1.png', ocrPrimitive: '原始文本1' },
        { reportImage: 'test2.png', ocrPrimitive: '原始文本2' }
      ]
    });
    
    if (uploadResponse.data.success) {
      testOcrDataId = uploadResponse.data.data.ocrData[0].id;
      log.success(`批量上传OCR数据成功，共${uploadResponse.data.data.createdCount}个`);
    }
    
    // 获取OCR数据列表
    const listResponse = await api.get(`/ocrdata/workspace/${testWorkspaceId}?limit=5&offset=0`);
    if (listResponse.data.success) {
      log.success(`获取OCR数据列表成功，共${listResponse.data.data.totalCount}个`);
    }
    
    // 获取单个OCR数据
    const getResponse = await api.get(`/ocrdata/${testOcrDataId}`);
    if (getResponse.data.success) {
      log.success('获取单个OCR数据成功');
    }
    
    // 批量删除OCR数据
    const deleteResponse = await api.delete('/ocrdata/batch', {
      data: { idArray: [testOcrDataId] }
    });
    
    if (deleteResponse.data.success) {
      log.success(`批量删除OCR数据成功，共${deleteResponse.data.data.deletedCount}个`);
    }
    
    // 触发OCR处理
    const processResponse = await api.post('/ocrdata/process', {
      batchSize: 10
    });
    
    if (processResponse.data.success) {
      log.success('触发OCR处理成功');
    }
    
  } catch (error) {
    log.error(`OCR数据测试失败: ${error.message}`);
    throw error;
  }
};

// 6. 健康检查测试
const testHealthCheck = async () => {
  log.info('测试健康检查API...');
  
  try {
    const response = await api.get('/health/test');
    
    if (response.data.status === 'ok' && 
        response.data.scheduler && 
        response.data.ocrProcessor && 
        response.data.wsServer) {
      log.success('健康检查成功');
    } else {
      throw new Error('健康检查响应格式不正确');
    }
    
  } catch (error) {
    log.error(`健康检查测试失败: ${error.message}`);
    throw error;
  }
};

// 7. WebSocket测试
const testWebSocket = async () => {
  log.info('测试WebSocket连接...');
  
  return new Promise((resolve, reject) => {
    try {
      const ws = new WebSocket(`${WS_URL}?token=${authToken}`);
      
      ws.on('open', () => {
        log.success('WebSocket连接建立成功');
        
        // 发送ping消息
        ws.send(JSON.stringify({ type: 'ping' }));
        
        // 发送echo消息
        ws.send(JSON.stringify({
          type: 'echo',
          data: { message: 'Hello WebSocket' }
        }));
      });
      
      let messageCount = 0;
      const expectedMessages = 3; // auth_success, pong, echo_response
      
      ws.on('message', (data) => {
        try {
          const message = JSON.parse(data);
          messageCount++;
          
          switch (message.type) {
            case 'auth_success':
              log.success('WebSocket认证成功');
              break;
            case 'pong':
              log.success('收到pong响应');
              break;
            case 'echo_response':
              if (message.data.message === 'Hello WebSocket') {
                log.success('收到echo响应');
              }
              break;
            default:
              log.warn(`收到未知消息类型: ${message.type}`);
          }
          
          if (messageCount >= expectedMessages) {
            ws.close();
          }
          
        } catch (error) {
          log.error(`解析WebSocket消息失败: ${error.message}`);
        }
      });
      
      ws.on('close', () => {
        log.success('WebSocket连接关闭');
        resolve();
      });
      
      ws.on('error', (error) => {
        log.error(`WebSocket错误: ${error.message}`);
        reject(error);
      });
      
      // 超时处理
      setTimeout(() => {
        if (ws.readyState === WebSocket.OPEN) {
          ws.close();
        }
        resolve();
      }, 5000);
      
    } catch (error) {
      log.error(`WebSocket测试失败: ${error.message}`);
      reject(error);
    }
  });
};

// 清理测试数据
const cleanup = async () => {
  log.info('清理测试数据...');
  
  try {
    if (testLabReportId) {
      await api.delete(`/labreport/${testLabReportId}`);
    }
    
    if (testWorkspaceId) {
      await api.post(`/workspace/delete/${testWorkspaceId}`);
    }
    
    log.success('测试数据清理完成');
  } catch (error) {
    log.warn(`清理测试数据时出错: ${error.message}`);
  }
};

// 主函数
const main = async () => {
  try {
    await runTests();
    await cleanup();
  } catch (error) {
    log.error(`测试执行失败: ${error.message}`);
    process.exit(1);
  }
};

// 检查服务器是否运行
const checkServer = async () => {
  try {
    await axios.get(`${BASE_URL}/health/test`, { timeout: 3000 });
    return true;
  } catch (error) {
    return false;
  }
};

// 启动测试
const startTest = async () => {
  log.info('检查服务器状态...');
  
  const serverRunning = await checkServer();
  if (!serverRunning) {
    log.error('服务器未运行，请先启动 mockServer/server.js');
    log.info('启动命令: node mockServer/server.js');
    process.exit(1);
  }
  
  log.success('服务器运行正常，开始测试...');
  await main();
};

// 运行测试
if (require.main === module) {
  startTest();
}

module.exports = {
  runTests,
  testLogin,
  testWorkspaces,
  testLabReports,
  testLabReportItems,
  testOcrData,
  testHealthCheck,
  testWebSocket
}; 