const express = require('express');
const WebSocket = require('ws');
const http = require('http');
const jwt = require('jsonwebtoken');
const cors = require('cors');
const path = require('path');

// 配置
const config = {
  HTTP_SERVER_PORT: process.env.HTTP_SERVER_PORT || 3000,
  SECRET_KEY: process.env.SECRET_KEY || 'your-secret-key',
  OCR_PROCESSOR_DELAY: process.env.OCR_PROCESSOR_DELAY || 30000,
  OCR_PROCESSOR_BATCH_SIZE: process.env.OCR_PROCESSOR_BATCH_SIZE || 5,
  AI_PROCESSOR_TIMEOUT: process.env.AI_PROCESSOR_TIMEOUT || 60000,
  WS_SERVER_HEARTBEAT_INTERVAL: process.env.WS_SERVER_HEARTBEAT_INTERVAL || 60000
};

// 内存数据存储
const mockData = {
  users: [
    { id: 1, username: 'alice', password: 'mypassword' },
    { id: 2, username: 'bob', password: 'mypassword' }
  ],
  workspaces: [
    { 
      id: 1, 
      name: '体检报告2024', 
      userId: 1, 
      createdAt: new Date('2024-01-15T08:00:00.000Z'), 
      updatedAt: new Date('2024-01-15T08:00:00.000Z') 
    },
    { 
      id: 2, 
      name: '住院检查', 
      userId: 1, 
      createdAt: new Date('2024-02-01T09:00:00.000Z'), 
      updatedAt: new Date('2024-02-01T09:00:00.000Z') 
    },
    { 
      id: 3, 
      name: '复查报告', 
      userId: 1, 
      createdAt: new Date('2024-02-10T10:00:00.000Z'), 
      updatedAt: new Date('2024-02-10T10:00:00.000Z') 
    }
  ],
  labReports: [
    // 工作空间1: 体检报告2024 - 3个化验单
    {
      id: 10,
      patient: '张三',
      reportTime: new Date('2024-01-15T10:00:00.000Z'),
      doctor: '李医生',
      reportImage: '体检报告_张三_20240115.png',
      hospital: '市医院体检中心',
      workspaceId: 1,
      ocrdataId: 201,
      createdAt: new Date('2024-01-15T10:01:00.000Z'),
      updatedAt: new Date('2024-01-15T10:01:00.000Z')
    },
    {
      id: 11,
      patient: '李四',
      reportTime: new Date('2024-01-16T11:00:00.000Z'),
      doctor: '王医生',
      reportImage: '体检报告_李四_20240116.png',
      hospital: '市医院体检中心',
      workspaceId: 1,
      ocrdataId: 202,
      createdAt: new Date('2024-01-16T11:01:00.000Z'),
      updatedAt: new Date('2024-01-16T11:01:00.000Z')
    },
    {
      id: 12,
      patient: '王五',
      reportTime: new Date('2024-01-17T12:00:00.000Z'),
      doctor: '赵医生',
      reportImage: '体检报告_王五_20240117.png',
      hospital: '市医院体检中心',
      workspaceId: 1,
      ocrdataId: 203,
      createdAt: new Date('2024-01-17T12:01:00.000Z'),
      updatedAt: new Date('2024-01-17T12:01:00.000Z')
    },
    
    // 工作空间2: 住院检查 - 3个化验单
    {
      id: 20,
      patient: '赵六',
      reportTime: new Date('2024-02-01T08:00:00.000Z'),
      doctor: '孙医生',
      reportImage: '住院检查_赵六_20240201.png',
      hospital: '市医院内科',
      workspaceId: 2,
      ocrdataId: 204,
      createdAt: new Date('2024-02-01T08:01:00.000Z'),
      updatedAt: new Date('2024-02-01T08:01:00.000Z')
    },
    {
      id: 21,
      patient: '孙七',
      reportTime: new Date('2024-02-02T09:00:00.000Z'),
      doctor: '周医生',
      reportImage: '住院检查_孙七_20240202.png',
      hospital: '市医院内科',
      workspaceId: 2,
      ocrdataId: 205,
      createdAt: new Date('2024-02-02T09:01:00.000Z'),
      updatedAt: new Date('2024-02-02T09:01:00.000Z')
    },
    {
      id: 22,
      patient: '周八',
      reportTime: new Date('2024-02-03T10:00:00.000Z'),
      doctor: '吴医生',
      reportImage: '住院检查_周八_20240203.png',
      hospital: '市医院内科',
      workspaceId: 2,
      ocrdataId: 206,
      createdAt: new Date('2024-02-03T10:01:00.000Z'),
      updatedAt: new Date('2024-02-03T10:01:00.000Z')
    },
    
    // 工作空间3: 复查报告 - 3个化验单
    {
      id: 30,
      patient: '吴九',
      reportTime: new Date('2024-02-10T14:00:00.000Z'),
      doctor: '郑医生',
      reportImage: '复查报告_吴九_20240210.png',
      hospital: '市医院门诊部',
      workspaceId: 3,
      ocrdataId: 207,
      createdAt: new Date('2024-02-10T14:01:00.000Z'),
      updatedAt: new Date('2024-02-10T14:01:00.000Z')
    },
    {
      id: 31,
      patient: '郑十',
      reportTime: new Date('2024-02-11T15:00:00.000Z'),
      doctor: '钱医生',
      reportImage: '复查报告_郑十_20240211.png',
      hospital: '市医院门诊部',
      workspaceId: 3,
      ocrdataId: 208,
      createdAt: new Date('2024-02-11T15:01:00.000Z'),
      updatedAt: new Date('2024-02-11T15:01:00.000Z')
    },
    {
      id: 32,
      patient: '钱十一',
      reportTime: new Date('2024-02-12T16:00:00.000Z'),
      doctor: '冯医生',
      reportImage: '复查报告_钱十一_20240212.png',
      hospital: '市医院门诊部',
      workspaceId: 3,
      ocrdataId: 209,
      createdAt: new Date('2024-02-12T16:01:00.000Z'),
      updatedAt: new Date('2024-02-12T16:01:00.000Z')
    }
  ],
  labReportItems: [
    // 工作空间1: 体检报告2024 - 张三的检验项目
    {
      id: 100,
      labReportId: 10,
      itemName: '白细胞计数',
      result: '7.65',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-01-15T10:01:00.000Z'),
      updatedAt: new Date('2024-01-15T10:01:00.000Z')
    },
    {
      id: 101,
      labReportId: 10,
      itemName: '红细胞计数',
      result: '4.52',
      unit: '10^12/L',
      referenceValue: '4.0-5.5',
      createdAt: new Date('2024-01-15T10:01:00.000Z'),
      updatedAt: new Date('2024-01-15T10:01:00.000Z')
    },
    {
      id: 102,
      labReportId: 10,
      itemName: '血红蛋白',
      result: '135',
      unit: 'g/L',
      referenceValue: '130-175',
      createdAt: new Date('2024-01-15T10:01:00.000Z'),
      updatedAt: new Date('2024-01-15T10:01:00.000Z')
    },
    {
      id: 103,
      labReportId: 10,
      itemName: '血小板计数',
      result: '280',
      unit: '10^9/L',
      referenceValue: '100-300',
      createdAt: new Date('2024-01-15T10:01:00.000Z'),
      updatedAt: new Date('2024-01-15T10:01:00.000Z')
    },
    
    // 李四的检验项目
    {
      id: 110,
      labReportId: 11,
      itemName: '白细胞计数',
      result: '6.8',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-01-16T11:01:00.000Z'),
      updatedAt: new Date('2024-01-16T11:01:00.000Z')
    },
    {
      id: 111,
      labReportId: 11,
      itemName: '红细胞计数',
      result: '4.8',
      unit: '10^12/L',
      referenceValue: '4.0-5.5',
      createdAt: new Date('2024-01-16T11:01:00.000Z'),
      updatedAt: new Date('2024-01-16T11:01:00.000Z')
    },
    {
      id: 112,
      labReportId: 11,
      itemName: '丙氨酸转氨酶',
      result: '25',
      unit: 'U/L',
      referenceValue: '7-40',
      createdAt: new Date('2024-01-16T11:01:00.000Z'),
      updatedAt: new Date('2024-01-16T11:01:00.000Z')
    },
    
    // 王五的检验项目
    {
      id: 120,
      labReportId: 12,
      itemName: '白细胞计数',
      result: '8.2',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-01-17T12:01:00.000Z'),
      updatedAt: new Date('2024-01-17T12:01:00.000Z')
    },
    {
      id: 121,
      labReportId: 12,
      itemName: '尿蛋白',
      result: '阴性',
      unit: '',
      referenceValue: '阴性',
      createdAt: new Date('2024-01-17T12:01:00.000Z'),
      updatedAt: new Date('2024-01-17T12:01:00.000Z')
    },
    {
      id: 122,
      labReportId: 12,
      itemName: '尿糖',
      result: '阴性',
      unit: '',
      referenceValue: '阴性',
      createdAt: new Date('2024-01-17T12:01:00.000Z'),
      updatedAt: new Date('2024-01-17T12:01:00.000Z')
    },
    
    // 工作空间2: 住院检查 - 赵六的检验项目
    {
      id: 200,
      labReportId: 20,
      itemName: '白细胞计数',
      result: '12.5',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-01T08:01:00.000Z'),
      updatedAt: new Date('2024-02-01T08:01:00.000Z')
    },
    {
      id: 201,
      labReportId: 20,
      itemName: 'C反应蛋白',
      result: '45.2',
      unit: 'mg/L',
      referenceValue: '0-3',
      createdAt: new Date('2024-02-01T08:01:00.000Z'),
      updatedAt: new Date('2024-02-01T08:01:00.000Z')
    },
    {
      id: 202,
      labReportId: 20,
      itemName: '降钙素原',
      result: '2.8',
      unit: 'ng/mL',
      referenceValue: '0-0.5',
      createdAt: new Date('2024-02-01T08:01:00.000Z'),
      updatedAt: new Date('2024-02-01T08:01:00.000Z')
    },
    
    // 孙七的检验项目
    {
      id: 210,
      labReportId: 21,
      itemName: '白细胞计数',
      result: '9.8',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-02T09:01:00.000Z'),
      updatedAt: new Date('2024-02-02T09:01:00.000Z')
    },
    {
      id: 211,
      labReportId: 21,
      itemName: '血肌酐',
      result: '156',
      unit: 'μmol/L',
      referenceValue: '59-104',
      createdAt: new Date('2024-02-02T09:01:00.000Z'),
      updatedAt: new Date('2024-02-02T09:01:00.000Z')
    },
    {
      id: 212,
      labReportId: 21,
      itemName: '尿素氮',
      result: '12.8',
      unit: 'mmol/L',
      referenceValue: '2.9-8.2',
      createdAt: new Date('2024-02-02T09:01:00.000Z'),
      updatedAt: new Date('2024-02-02T09:01:00.000Z')
    },
    
    // 周八的检验项目
    {
      id: 220,
      labReportId: 22,
      itemName: '白细胞计数',
      result: '7.2',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-03T10:01:00.000Z'),
      updatedAt: new Date('2024-02-03T10:01:00.000Z')
    },
    {
      id: 221,
      labReportId: 22,
      itemName: '总胆红素',
      result: '28.5',
      unit: 'μmol/L',
      referenceValue: '3.4-20.5',
      createdAt: new Date('2024-02-03T10:01:00.000Z'),
      updatedAt: new Date('2024-02-03T10:01:00.000Z')
    },
    {
      id: 222,
      labReportId: 22,
      itemName: '直接胆红素',
      result: '8.2',
      unit: 'μmol/L',
      referenceValue: '0-6.8',
      createdAt: new Date('2024-02-03T10:01:00.000Z'),
      updatedAt: new Date('2024-02-03T10:01:00.000Z')
    },
    
    // 工作空间3: 复查报告 - 吴九的检验项目
    {
      id: 300,
      labReportId: 30,
      itemName: '白细胞计数',
      result: '6.5',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-10T14:01:00.000Z'),
      updatedAt: new Date('2024-02-10T14:01:00.000Z')
    },
    {
      id: 301,
      labReportId: 30,
      itemName: '红细胞计数',
      result: '4.6',
      unit: '10^12/L',
      referenceValue: '4.0-5.5',
      createdAt: new Date('2024-02-10T14:01:00.000Z'),
      updatedAt: new Date('2024-02-10T14:01:00.000Z')
    },
    {
      id: 302,
      labReportId: 30,
      itemName: '血红蛋白',
      result: '142',
      unit: 'g/L',
      referenceValue: '130-175',
      createdAt: new Date('2024-02-10T14:01:00.000Z'),
      updatedAt: new Date('2024-02-10T14:01:00.000Z')
    },
    
    // 郑十的检验项目
    {
      id: 310,
      labReportId: 31,
      itemName: '白细胞计数',
      result: '7.8',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-11T15:01:00.000Z'),
      updatedAt: new Date('2024-02-11T15:01:00.000Z')
    },
    {
      id: 311,
      labReportId: 31,
      itemName: '丙氨酸转氨酶',
      result: '32',
      unit: 'U/L',
      referenceValue: '7-40',
      createdAt: new Date('2024-02-11T15:01:00.000Z'),
      updatedAt: new Date('2024-02-11T15:01:00.000Z')
    },
    {
      id: 312,
      labReportId: 31,
      itemName: '天门冬氨酸转氨酶',
      result: '28',
      unit: 'U/L',
      referenceValue: '13-35',
      createdAt: new Date('2024-02-11T15:01:00.000Z'),
      updatedAt: new Date('2024-02-11T15:01:00.000Z')
    },
    
    // 钱十一的检验项目
    {
      id: 320,
      labReportId: 32,
      itemName: '白细胞计数',
      result: '6.9',
      unit: '10^9/L',
      referenceValue: '3.5-9.5',
      createdAt: new Date('2024-02-12T16:01:00.000Z'),
      updatedAt: new Date('2024-02-12T16:01:00.000Z')
    },
    {
      id: 321,
      labReportId: 32,
      itemName: '尿蛋白',
      result: '阴性',
      unit: '',
      referenceValue: '阴性',
      createdAt: new Date('2024-02-12T16:01:00.000Z'),
      updatedAt: new Date('2024-02-12T16:01:00.000Z')
    },
    {
      id: 322,
      labReportId: 32,
      itemName: '尿潜血',
      result: '阴性',
      unit: '',
      referenceValue: '阴性',
      createdAt: new Date('2024-02-12T16:01:00.000Z'),
      updatedAt: new Date('2024-02-12T16:01:00.000Z')
    }
  ],
  ocrData: [
    {
      id: 201,
      reportImage: '体检报告_张三_20240115.png',
      workspaceId: 1,
      createdAt: new Date('2024-01-15T10:20:00.000Z'),
      updatedAt: new Date('2024-01-15T10:20:00.000Z')
    },
    {
      id: 202,
      reportImage: '体检报告_李四_20240116.png',
      workspaceId: 1,
      createdAt: new Date('2024-01-16T11:20:00.000Z'),
      updatedAt: new Date('2024-01-16T11:20:00.000Z')
    },
    {
      id: 203,
      reportImage: '体检报告_王五_20240117.png',
      workspaceId: 1,
      createdAt: new Date('2024-01-17T12:20:00.000Z'),
      updatedAt: new Date('2024-01-17T12:20:00.000Z')
    },
    {
      id: 204,
      reportImage: '住院检查_赵六_20240201.png',
      workspaceId: 2,
      createdAt: new Date('2024-02-01T08:20:00.000Z'),
      updatedAt: new Date('2024-02-01T08:20:00.000Z')
    },
    {
      id: 205,
      reportImage: '住院检查_孙七_20240202.png',
      workspaceId: 2,
      createdAt: new Date('2024-02-02T09:20:00.000Z'),
      updatedAt: new Date('2024-02-02T09:20:00.000Z')
    },
    {
      id: 206,
      reportImage: '住院检查_周八_20240203.png',
      workspaceId: 2,
      createdAt: new Date('2024-02-03T10:20:00.000Z'),
      updatedAt: new Date('2024-02-03T10:20:00.000Z')
    },
    {
      id: 207,
      reportImage: '复查报告_吴九_20240210.png',
      workspaceId: 3,
      createdAt: new Date('2024-02-10T14:20:00.000Z'),
      updatedAt: new Date('2024-02-10T14:20:00.000Z')
    },
    {
      id: 208,
      reportImage: '复查报告_郑十_20240211.png',
      workspaceId: 3,
      createdAt: new Date('2024-02-11T15:20:00.000Z'),
      updatedAt: new Date('2024-02-11T15:20:00.000Z')
    },
    {
      id: 209,
      reportImage: '复查报告_钱十一_20240212.png',
      workspaceId: 3,
      createdAt: new Date('2024-02-12T16:20:00.000Z'),
      updatedAt: new Date('2024-02-12T16:20:00.000Z')
    }
  ]
};

// 创建Express应用
const app = express();
const server = http.createServer(app);

// 中间件
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, '..')));

// 请求/响应详细日志中间件
app.use((req, res, next) => {
  const start = Date.now();

  // 打印请求信息
  console.log(`\n>>> HTTP REQUEST: ${req.method} ${req.originalUrl}`);
  console.log('Headers:', JSON.stringify(req.headers, null, 2));
  if (req.body && Object.keys(req.body).length > 0) {
    console.log('Body:', JSON.stringify(req.body, null, 2));
  } else {
    console.log('Body: <empty>');
  }

  // 捕获并打印响应信息
  const originalJson = res.json.bind(res);
  const originalSend = res.send.bind(res);

  res.json = (body) => {
    const durationMs = Date.now() - start;
    console.log(`<<< HTTP RESPONSE: ${req.method} ${req.originalUrl} (${res.statusCode}) - ${durationMs}ms`);
    console.log('Response Headers:', JSON.stringify(res.getHeaders ? res.getHeaders() : {}, null, 2));
    console.log('Response Body:', JSON.stringify(body, null, 2));
    return originalJson(body);
  };

  res.send = (body) => {
    const durationMs = Date.now() - start;
    console.log(`<<< HTTP RESPONSE: ${req.method} ${req.originalUrl} (${res.statusCode}) - ${durationMs}ms`);
    console.log('Response Headers:', JSON.stringify(res.getHeaders ? res.getHeaders() : {}, null, 2));
    try {
      const maybeJson = typeof body === 'string' ? body : JSON.stringify(body);
      console.log('Response Body:', maybeJson);
    } catch (_) {
      console.log('Response Body: <non-json>');
    }
    return originalSend(body);
  };

  next();
});

// JWT认证中间件
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, config.SECRET_KEY, (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = user;
    next();
  });
};

// 工具函数
const generateId = (collection) => {
  const maxId = Math.max(0, ...collection.map(item => item.id));
  return maxId + 1;
};

const findWorkspace = (workspaceId, userId) => {
  return mockData.workspaces.find(w => w.id === parseInt(workspaceId) && w.userId === userId);
};

const findLabReport = (labReportId, userId) => {
  const report = mockData.labReports.find(r => r.id === parseInt(labReportId));
  if (!report) return null;
  
  const workspace = findWorkspace(report.workspaceId, userId);
  return workspace ? report : null;
};

// 生成模拟数据的辅助函数
const generatePatientNameFromImage = (imageName) => {
  // 从图片名称中提取患者姓名，如果没有则生成随机姓名
  const nameMatch = imageName.match(/([^_]+)_([^_]+)_/);
  if (nameMatch && nameMatch[2]) {
    return nameMatch[2]; // 返回第二个下划线之间的部分作为患者姓名
  }
  
  // 随机生成中文姓名
  const surnames = ['张', '李', '王', '赵', '陈', '刘', '杨', '黄', '周', '吴', '徐', '孙', '胡', '朱', '高', '林', '何', '郭', '马', '罗'];
  const givenNames = ['伟', '芳', '娜', '敏', '静', '丽', '强', '磊', '军', '洋', '勇', '艳', '杰', '娟', '涛', '明', '超', '秀', '霞', '平'];
  
  const randomSurname = surnames[Math.floor(Math.random() * surnames.length)];
  const randomGivenName = givenNames[Math.floor(Math.random() * givenNames.length)];
  
  return randomSurname + randomGivenName;
};

const generateRandomDoctorName = () => {
  const surnames = ['李', '王', '张', '刘', '陈', '杨', '赵', '黄', '周', '吴'];
  const givenNames = ['医生', '主任', '教授', '医师', '专家'];
  
  const randomSurname = surnames[Math.floor(Math.random() * surnames.length)];
  const randomGivenName = givenNames[Math.floor(Math.random() * givenNames.length)];
  
  return randomSurname + randomGivenName;
};

const generateRandomHospitalName = () => {
  const hospitals = [
    '市医院体检中心',
    '市医院内科',
    '市医院门诊部',
    '省人民医院',
    '市中心医院',
    '第一人民医院',
    '第二人民医院',
    '中医院',
    '妇幼保健院',
    '肿瘤医院'
  ];
  
  return hospitals[Math.floor(Math.random() * hospitals.length)];
};

const generateRandomLabReportItems = (labReportId, itemCount) => {
  const commonLabItems = [
    { name: '白细胞计数', unit: '10^9/L', referenceValue: '3.5-9.5' },
    { name: '红细胞计数', unit: '10^12/L', referenceValue: '4.0-5.5' },
    { name: '血红蛋白', unit: 'g/L', referenceValue: '130-175' },
    { name: '血小板计数', unit: '10^9/L', referenceValue: '100-300' },
    { name: '丙氨酸转氨酶', unit: 'U/L', referenceValue: '7-40' },
    { name: '天门冬氨酸转氨酶', unit: 'U/L', referenceValue: '13-35' },
    { name: '总胆红素', unit: 'μmol/L', referenceValue: '3.4-20.5' },
    { name: '直接胆红素', unit: 'μmol/L', referenceValue: '0-6.8' },
    { name: '血肌酐', unit: 'μmol/L', referenceValue: '59-104' },
    { name: '尿素氮', unit: 'mmol/L', referenceValue: '2.9-8.2' },
    { name: 'C反应蛋白', unit: 'mg/L', referenceValue: '0-3' },
    { name: '降钙素原', unit: 'ng/mL', referenceValue: '0-0.5' },
    { name: '尿蛋白', unit: '', referenceValue: '阴性' },
    { name: '尿糖', unit: '', referenceValue: '阴性' },
    { name: '尿潜血', unit: '', referenceValue: '阴性' },
    { name: '血糖', unit: 'mmol/L', referenceValue: '3.9-6.1' },
    { name: '总胆固醇', unit: 'mmol/L', referenceValue: '3.1-5.7' },
    { name: '甘油三酯', unit: 'mmol/L', referenceValue: '0.56-1.7' },
    { name: '高密度脂蛋白胆固醇', unit: 'mmol/L', referenceValue: '0.9-1.68' },
    { name: '低密度脂蛋白胆固醇', unit: 'mmol/L', referenceValue: '0-3.4' }
  ];
  
  const items = [];
  const shuffledItems = [...commonLabItems].sort(() => Math.random() - 0.5);
  
  for (let i = 0; i < itemCount && i < shuffledItems.length; i++) {
    const baseItem = shuffledItems[i];
    let result, isAbnormal;
    
    // 根据检验项目类型生成合理的结果值
    if (baseItem.name.includes('白细胞') || baseItem.name.includes('红细胞') || baseItem.name.includes('血小板')) {
      // 血细胞计数类
      const min = parseFloat(baseItem.referenceValue.split('-')[0]);
      const max = parseFloat(baseItem.referenceValue.split('-')[1]);
      result = (Math.random() * (max - min) + min).toFixed(2);
      isAbnormal = Math.random() < 0.2; // 20%概率异常
    } else if (baseItem.name.includes('转氨酶') || baseItem.name.includes('胆红素') || baseItem.name.includes('肌酐') || baseItem.name.includes('尿素')) {
      // 生化指标类
      const min = parseFloat(baseItem.referenceValue.split('-')[0]);
      const max = parseFloat(baseItem.referenceValue.split('-')[1]);
      result = (Math.random() * (max - min) + min).toFixed(1);
      isAbnormal = Math.random() < 0.15; // 15%概率异常
    } else if (baseItem.name.includes('尿') || baseItem.name.includes('阴性')) {
      // 定性检查类
      result = Math.random() < 0.9 ? '阴性' : '阳性';
      isAbnormal = result === '阳性';
    } else {
      // 其他数值类
      const min = parseFloat(baseItem.referenceValue.split('-')[0]);
      const max = parseFloat(baseItem.referenceValue.split('-')[1]);
      result = (Math.random() * (max - min) + min).toFixed(2);
      isAbnormal = Math.random() < 0.1; // 10%概率异常
    }
    
    // 如果异常，适当调整结果值
    if (isAbnormal) {
      if (typeof result === 'string') {
        result = result === '阴性' ? '阳性' : '阴性';
      } else {
        const min = parseFloat(baseItem.referenceValue.split('-')[0]);
        const max = parseFloat(baseItem.referenceValue.split('-')[1]);
        if (Math.random() < 0.5) {
          result = (Math.random() * min * 0.8).toFixed(2); // 低于正常值
        } else {
          result = (max + Math.random() * max * 0.5).toFixed(2); // 高于正常值
        }
      }
    }
    
    items.push({
      id: generateId(mockData.labReportItems),
      labReportId: labReportId,
      itemName: baseItem.name,
      result: result,
      unit: baseItem.unit,
      referenceValue: baseItem.referenceValue,
      createdAt: new Date(),
      updatedAt: new Date()
    });
  }
  
  return items;
};

// 1. 登录 API
app.post('/login', (req, res) => {
  const { username, password } = req.body;

  if (!username || !password) {
    return res.status(400).json({ error: 'Username and password are required' });
  }

  const user = mockData.users.find(u => u.username === username && u.password === password);
  
  if (!user) {
    return res.status(401).json({ error: 'Invalid credentials' });
  }

  const token = jwt.sign(
    { id: user.id, username: user.username },
    config.SECRET_KEY,
    { expiresIn: '1h' }
  );

  res.json({
    username: user.username,
    token: token
  });
});

app.get('/login/checkToken', (req, res) => {
  const { username, token } = req.query;

  if (!username || !token) {
    return res.status(400).json({ error: 'Username and token are required' });
  }

  try {
    const decoded = jwt.verify(token, config.SECRET_KEY);
    
    // 检查用户是否存在
    const user = mockData.users.find(u => u.id === decoded.id);
    if (!user) {
      return res.status(401).json({ 
        error: 'User not found', 
        valid: false 
      });
    }

    // 检查用户名是否匹配
    if (decoded.username !== username) {
      return res.status(401).json({ 
        error: 'Token username mismatch', 
        valid: false 
      });
    }

    // 检查token是否过期
    const currentTime = Math.floor(Date.now() / 1000);
    if (decoded.exp && decoded.exp < currentTime) {
      return res.status(401).json({ 
        error: 'Token expired', 
        valid: false 
      });
    }

    res.json({
      valid: true,
      username: decoded.username,
      expiresAt: decoded.exp
    });

  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ 
        error: 'Token expired', 
        valid: false 
      });
    } else if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ 
        error: 'Invalid token', 
        valid: false 
      });
    } else {
      return res.status(401).json({ 
        error: 'Token verification failed', 
        valid: false 
      });
    }
  }
});

// 2. 工作空间 API
app.post('/workspace/create', authenticateToken, (req, res) => {
  const { name } = req.body;

  if (!name) {
    return res.status(400).json({ error: '缺少必要参数: name' });
  }

  const newWorkspace = {
    id: generateId(mockData.workspaces),
    name: name,
    userId: req.user.id,
    createdAt: new Date(),
    updatedAt: new Date()
  };

  mockData.workspaces.push(newWorkspace);
  res.json(newWorkspace);
});

app.post('/workspace/delete/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '未找到对应workspace' });
  }

  // 删除工作空间及其相关数据
  mockData.workspaces = mockData.workspaces.filter(w => w.id !== workspaceId);
  mockData.labReports = mockData.labReports.filter(r => r.workspaceId !== workspaceId);
  mockData.ocrData = mockData.ocrData.filter(o => o.workspaceId !== workspaceId);

  res.json({ id: workspaceId });
});

app.get('/workspace/', authenticateToken, (req, res) => {
  const userWorkspaces = mockData.workspaces.filter(w => w.userId === req.user.id);
  res.json(userWorkspaces);
});

app.get('/workspace/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '未找到对应workspace' });
  }

  res.json(workspace);
});

app.get('/workspace/:workspaceId/patients', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '未找到对应workspace' });
  }

  // 获取该工作空间下所有患者的姓名（去重）
  const patients = [...new Set(
    mockData.labReports
      .filter(report => report.workspaceId === workspaceId)
      .map(report => report.patient)
  )];

  res.json({
    workspaceId: workspaceId,
    workspaceName: workspace.name,
    patients: patients
  });
});

app.get('/workspace/:workspaceId/report-items', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '未找到对应workspace' });
  }

  // 获取该工作空间下所有报告项目的名称（去重）
  const reportItems = [...new Set(
    mockData.labReportItems
      .filter(item => {
        const report = mockData.labReports.find(r => r.id === item.labReportId);
        return report && report.workspaceId === workspaceId;
      })
      .map(item => item.itemName)
  )];

  res.json({
    workspaceId: workspaceId,
    workspaceName: workspace.name,
    reportItems: reportItems
  });
});

// 3. 实验室报告 API
app.get('/labreport/count/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  const count = mockData.labReports.filter(r => r.workspaceId === workspaceId).length;
  res.json({ count });
});

app.get('/labreport/workspace/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  const reports = mockData.labReports.filter(r => r.workspaceId === workspaceId);
  res.json(reports);
});

app.get('/labreport/workspace/:workspaceId/paginated', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const workspace = findWorkspace(workspaceId, req.user.id);

  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  const page = parseInt(req.query.page) || 1;
  const pageSize = parseInt(req.query.pageSize) || 10;
  const reports = mockData.labReports.filter(r => r.workspaceId === workspaceId);
  
  const startIndex = (page - 1) * pageSize;
  const endIndex = startIndex + pageSize;
  const paginatedReports = reports.slice(startIndex, endIndex);

  res.json({
    reports: paginatedReports,
    pagination: {
      currentPage: page,
      pageSize: pageSize,
      totalCount: reports.length,
      totalPages: Math.ceil(reports.length / pageSize),
      hasNext: endIndex < reports.length,
      hasPrev: page > 1
    }
  });
});

app.get('/labreport/:labReportId', authenticateToken, (req, res) => {
  const labReportId = parseInt(req.params.labReportId);
  const report = findLabReport(labReportId, req.user.id);

  if (!report) {
    return res.status(404).json({ error: '检验报告不存在' });
  }

  const items = mockData.labReportItems.filter(item => item.labReportId === labReportId);
  res.json({ ...report, items });
});

app.put('/labreport/:labReportId', authenticateToken, (req, res) => {
  const labReportId = parseInt(req.params.labReportId);
  const report = findLabReport(labReportId, req.user.id);

  if (!report) {
    return res.status(404).json({ error: '检验报告不存在' });
  }

  Object.assign(report, req.body, { updatedAt: new Date() });
  res.json(report);
});

app.delete('/labreport/:labReportId', authenticateToken, (req, res) => {
  const labReportId = parseInt(req.params.labReportId);
  const report = findLabReport(labReportId, req.user.id);

  if (!report) {
    return res.status(404).json({ error: '检验报告不存在' });
  }

  mockData.labReports = mockData.labReports.filter(r => r.id !== labReportId);
  mockData.labReportItems = mockData.labReportItems.filter(item => item.labReportId !== labReportId);

  res.json({ id: labReportId, message: '检验报告删除成功' });
});

app.post('/labreport/search', authenticateToken, (req, res) => {
  const { workspaceId, patients, itemNames, startDate, endDate, page = 1, pageSize = 10 } = req.body;

  if (!workspaceId) {
    return res.status(400).json({ error: '工作空间ID是必需的' });
  }

  if (!patients || patients.length === 0) {
    return res.status(400).json({ error: '患者姓名列表是必需的且不能为空' });
  }

  const workspace = findWorkspace(workspaceId, req.user.id);
  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  let reports = mockData.labReports.filter(r => r.workspaceId === workspaceId);

  // 过滤患者
  if (patients && patients.length > 0) {
    reports = reports.filter(r => patients.includes(r.patient));
  }

  // 过滤时间范围
  if (startDate && endDate) {
    const start = new Date(startDate);
    const end = new Date(endDate);
    reports = reports.filter(r => {
      const reportTime = new Date(r.reportTime);
      return reportTime >= start && reportTime <= end;
    });
  }

  // 过滤检验项目
  if (itemNames && itemNames.length > 0) {
    const reportIds = mockData.labReportItems
      .filter(item => itemNames.includes(item.itemName))
      .map(item => item.labReportId);
    reports = reports.filter(r => reportIds.includes(r.id));
  }

  const startIndex = (page - 1) * pageSize;
  const endIndex = startIndex + pageSize;
  const paginatedReports = reports.slice(startIndex, endIndex);

  res.json({
    reports: paginatedReports,
    pagination: {
      currentPage: page,
      pageSize: pageSize,
      totalCount: reports.length,
      totalPages: Math.ceil(reports.length / pageSize),
      hasNext: endIndex < reports.length,
      hasPrev: page > 1
    }
  });
});

app.post('/labreport/', authenticateToken, (req, res) => {
  const { patient, reportTime, doctor, workspaceId, items, ocrdataId } = req.body;

  const workspace = findWorkspace(workspaceId, req.user.id);
  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  const newReport = {
    id: generateId(mockData.labReports),
    patient,
    reportTime: new Date(reportTime),
    doctor,
    reportImage: 'new_report.png',
    hospital: '市医院',
    workspaceId,
    ocrdataId: ocrdataId || null,
    createdAt: new Date(),
    updatedAt: new Date()
  };

  mockData.labReports.push(newReport);

  // 添加检验项目
  const newItems = items.map(item => ({
    id: generateId(mockData.labReportItems),
    labReportId: newReport.id,
    ...item,
    createdAt: new Date(),
    updatedAt: new Date()
  }));

  mockData.labReportItems.push(...newItems);

  res.json({ ...newReport, items: newItems });
});

app.post('/labreport/workspace/:workspaceId/by-ocrdata', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const { ocrdataIds } = req.body;

  if (!ocrdataIds) {
    return res.status(400).json({ error: 'ocrdataIds参数是必需的且必须是数组' });
  }

  if (!Array.isArray(ocrdataIds) || ocrdataIds.length === 0) {
    return res.status(400).json({ error: 'ocrdataIds数组不能为空' });
  }

  const workspace = findWorkspace(workspaceId, req.user.id);
  if (!workspace) {
    return res.status(404).json({ error: '工作空间不存在' });
  }

  // 根据ocrdataIds查找对应的实验室报告
  const reports = mockData.labReports.filter(report => 
    report.workspaceId === workspaceId && 
    ocrdataIds.includes(report.ocrdataId)
  );

  res.json(reports);
});

// 4. 实验室报告项目 API
app.put('/labreportitem/:labReportItemId', authenticateToken, (req, res) => {
  const labReportItemId = parseInt(req.params.labReportItemId);
  
  if (isNaN(labReportItemId)) {
    return res.status(400).json({ 
      success: false, 
      message: '检验报告项目ID必须是有效的数字' 
    });
  }

  const item = mockData.labReportItems.find(i => i.id === labReportItemId);
  if (!item) {
    return res.status(404).json({ 
      success: false, 
      message: '检验报告项目不存在' 
    });
  }

  // 检查权限
  const report = findLabReport(item.labReportId, req.user.id);
  if (!report) {
    return res.status(403).json({ 
      success: false, 
      message: '没有权限修改此检验报告项目' 
    });
  }

  Object.assign(item, req.body, { updatedAt: new Date() });

  res.json({
    success: true,
    message: '检验报告项目更新成功',
    data: item
  });
});

app.get('/labreportitem/:labReportItemId', authenticateToken, (req, res) => {
  const labReportItemId = parseInt(req.params.labReportItemId);
  const item = mockData.labReportItems.find(i => i.id === labReportItemId);

  if (!item) {
    return res.status(404).json({ 
      success: false, 
      message: '检验报告项目不存在' 
    });
  }

  res.json({
    success: true,
    message: '获取检验报告项目成功',
    data: item
  });
});

app.delete('/labreportitem/:labReportItemId', authenticateToken, (req, res) => {
  const labReportItemId = parseInt(req.params.labReportItemId);
  const item = mockData.labReportItems.find(i => i.id === labReportItemId);

  if (!item) {
    return res.status(404).json({ 
      success: false, 
      message: '检验报告项目不存在' 
    });
  }

  mockData.labReportItems = mockData.labReportItems.filter(i => i.id !== labReportItemId);

  res.json({
    success: true,
    message: '检验报告项目删除成功',
    data: { id: labReportItemId }
  });
});

// 5. OCR数据 API
app.post('/ocrdata/batch/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const { ocrDataArray } = req.body;

  if (!ocrDataArray || ocrDataArray.length === 0) {
    return res.status(400).json({ 
      success: false, 
      message: 'OCR数据数组不能为空' 
    });
  }

  const workspace = findWorkspace(workspaceId, req.user.id);
  if (!workspace) {
    return res.status(404).json({ 
      success: false, 
      message: '工作空间不存在' 
    });
  }

  const newOcrData = ocrDataArray.map(data => ({
    id: generateId(mockData.ocrData),
    reportImage: data.reportImage,
    workspaceId,
    createdAt: new Date(),
    updatedAt: new Date()
  }));

  mockData.ocrData.push(...newOcrData);

  // 为每个OCR数据自动生成对应的实验室报告和检验项目
  const generatedReports = [];
  const generatedItems = [];

  newOcrData.forEach(ocrData => {
    // 生成患者姓名（基于图片名称）
    const patientName = generatePatientNameFromImage(ocrData.reportImage);
    
    // 生成报告时间（基于创建时间，随机偏移）
    const reportTime = new Date(ocrData.createdAt.getTime() + Math.random() * 86400000); // 随机偏移0-24小时
    
    // 生成医生姓名
    const doctorName = generateRandomDoctorName();
    
    // 生成医院名称
    const hospitalName = generateRandomHospitalName();
    
    // 创建实验室报告
    const newReport = {
      id: generateId(mockData.labReports),
      patient: patientName,
      reportTime: reportTime,
      doctor: doctorName,
      reportImage: ocrData.reportImage,
      hospital: hospitalName,
      workspaceId: workspaceId,
      ocrdataId: ocrData.id,
      createdAt: ocrData.createdAt,
      updatedAt: ocrData.updatedAt
    };
    
    mockData.labReports.push(newReport);
    generatedReports.push(newReport);
    
    // 生成检验项目（3-8个随机项目）
    const itemCount = Math.floor(Math.random() * 6) + 3; // 3-8个项目
    const reportItems = generateRandomLabReportItems(newReport.id, itemCount);
    
    mockData.labReportItems.push(...reportItems);
    generatedItems.push(...reportItems);
  });

  res.json({
    success: true,
    message: '批量上传成功，已自动生成对应的实验室报告',
    data: {
      createdCount: newOcrData.length,
      workspaceId,
      workspaceName: workspace.name,
      ocrData: newOcrData,
      generatedReports: generatedReports.length,
      generatedItems: generatedItems.length
    }
  });
});

app.get('/ocrdata/workspace/:workspaceId', authenticateToken, (req, res) => {
  const workspaceId = parseInt(req.params.workspaceId);
  const limit = parseInt(req.query.limit) || 10;
  const offset = parseInt(req.query.offset) || 0;

  const workspace = findWorkspace(workspaceId, req.user.id);
  if (!workspace) {
    return res.status(404).json({ 
      success: false, 
      message: '工作空间不存在' 
    });
  }

  const ocrData = mockData.ocrData.filter(o => o.workspaceId === workspaceId);
  const paginatedData = ocrData.slice(offset, offset + limit);

  res.json({
    success: true,
    message: '获取成功',
    data: {
      workspaceId,
      workspaceName: workspace.name,
      totalCount: ocrData.length,
      limit,
      offset,
      ocrData: paginatedData
    }
  });
});

app.get('/ocrdata/:ocrDataId', authenticateToken, (req, res) => {
  const ocrDataId = parseInt(req.params.ocrDataId);
  const ocrData = mockData.ocrData.find(o => o.id === ocrDataId);

  if (!ocrData) {
    return res.status(404).json({ 
      success: false, 
      message: 'OCR数据不存在' 
    });
  }

  const workspace = findWorkspace(ocrData.workspaceId, req.user.id);
  if (!workspace) {
    return res.status(403).json({ 
      success: false, 
      message: '没有权限访问此OCR数据' 
    });
  }

  res.json({
    success: true,
    message: '获取成功',
    data: {
      ...ocrData,
      workspaceName: workspace.name
    }
  });
});

app.delete('/ocrdata/batch', authenticateToken, (req, res) => {
  const { idArray } = req.body;

  if (!idArray || idArray.length === 0) {
    return res.status(400).json({ 
      success: false, 
      message: 'ID数组不能为空' 
    });
  }

  const deletedIds = [];
  idArray.forEach(id => {
    const ocrData = mockData.ocrData.find(o => o.id === id);
    if (ocrData) {
      const workspace = findWorkspace(ocrData.workspaceId, req.user.id);
      if (workspace) {
        mockData.ocrData = mockData.ocrData.filter(o => o.id !== id);
        deletedIds.push(id);
      }
    }
  });

  res.json({
    success: true,
    message: '批量删除成功',
    data: {
      deletedCount: deletedIds.length,
      deletedIds
    }
  });
});

app.post('/ocrdata/process', authenticateToken, (req, res) => {
  const { batchSize = 50 } = req.body;

  res.json({
    success: true,
    message: 'OCR处理已触发',
    data: { batchSize }
  });
});

// 6. 健康检查 API
app.get('/health/test', (req, res) => {
  res.json({
    status: 'ok',
    scheduler: {
      isRunning: true,
      lastRunTime: new Date(Date.now() - 300000).toISOString(),
      nextRunTime: new Date(Date.now() + 300000).toISOString(),
      taskCount: 5
    },
    ocrProcessor: {
      isProcessing: false,
      lastProcessTime: new Date(Date.now() - 600000).toISOString(),
      processedCount: 10
    },
    wsServer: {
      exists: true,
      activeConnections: wsServer.clients.size
    }
  });
});

// WebSocket服务器
const wsServer = new WebSocket.Server({ server });

// WebSocket连接管理
const sessions = new Map();
const userSessions = new Map();

wsServer.on('connection', (ws, req) => {
  const url = new URL(req.url, 'http://localhost');
  const token = url.searchParams.get('token');

  if (!token) {
    ws.send(JSON.stringify({
      type: 'auth_failure',
      message: 'JWT token验证失败',
      timestamp: new Date().toISOString()
    }));
    ws.close();
    return;
  }

  try {
    const decoded = jwt.verify(token, config.SECRET_KEY);
    const sessionId = `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    
    const session = {
      sessionId,
      userId: decoded.id.toString(),
      connectedAt: new Date(),
      lastActivity: new Date(),
      ipAddress: req.socket.remoteAddress,
      userAgent: req.headers['user-agent']
    };

    sessions.set(sessionId, session);
    
    if (!userSessions.has(decoded.id.toString())) {
      userSessions.set(decoded.id.toString(), []);
    }
    userSessions.get(decoded.id.toString()).push(sessionId);

    ws.sessionId = sessionId;
    ws.userId = decoded.id.toString();

    // 发送认证成功消息
    ws.send(JSON.stringify({
      type: 'auth_success',
      sessionId,
      userId: decoded.id.toString(),
      timestamp: new Date().toISOString()
    }));

    console.log(`WebSocket连接建立: 用户${decoded.id}, 会话${sessionId}`);

  } catch (error) {
    ws.send(JSON.stringify({
      type: 'auth_failure',
      message: 'JWT token验证失败',
      timestamp: new Date().toISOString()
    }));
    ws.close();
    return;
  }

  ws.on('message', (message) => {
    try {
      const data = JSON.parse(message);
      const session = sessions.get(ws.sessionId);
      if (session) {
        session.lastActivity = new Date();
      }

      switch (data.type) {
        case 'ping':
          ws.send(JSON.stringify({
            type: 'pong',
            timestamp: new Date().toISOString()
          }));
          break;

        case 'echo':
          ws.send(JSON.stringify({
            type: 'echo_response',
            data: data.data,
            timestamp: new Date().toISOString()
          }));
          break;

        default:
          ws.send(JSON.stringify({
            type: 'error',
            message: '未知消息类型',
            timestamp: new Date().toISOString()
          }));
      }
    } catch (error) {
      ws.send(JSON.stringify({
        type: 'error',
        message: '消息格式错误',
        timestamp: new Date().toISOString()
      }));
    }
  });

  ws.on('close', (code, reason) => {
    const session = sessions.get(ws.sessionId);
    if (session) {
      sessions.delete(ws.sessionId);
      
      const userSessionsList = userSessions.get(ws.userId);
      if (userSessionsList) {
        const index = userSessionsList.indexOf(ws.sessionId);
        if (index > -1) {
          userSessionsList.splice(index, 1);
        }
        if (userSessionsList.length === 0) {
          userSessions.delete(ws.userId);
        }
      }
    }
    console.log(`WebSocket连接关闭: 会话${ws.sessionId}`);
  });

  ws.on('error', (error) => {
    console.error('WebSocket错误:', error);
  });
});

// 心跳机制
setInterval(() => {
  wsServer.clients.forEach((client) => {
    if (client.readyState === WebSocket.OPEN) {
      client.ping();
    }
  });
}, config.WS_SERVER_HEARTBEAT_INTERVAL);

// 清理超时连接
setInterval(() => {
  const now = new Date();
  sessions.forEach((session, sessionId) => {
    if (now - session.lastActivity > 120000) { // 2分钟超时
      const ws = Array.from(wsServer.clients).find(client => client.sessionId === sessionId);
      if (ws) {
        ws.close(1000, 'Session timeout');
      }
    }
  });
}, 30000);

// 启动服务器
server.listen(config.HTTP_SERVER_PORT, () => {
  console.log(`Mock服务器启动成功`);
  console.log(`HTTP服务器运行在端口: ${config.HTTP_SERVER_PORT}`);
  console.log(`WebSocket服务器运行在端口: ${config.HTTP_SERVER_PORT}`);
  console.log(`UI文档访问地址: http://localhost:${config.HTTP_SERVER_PORT}/UI设计文档.html`);
});

module.exports = { app, wsServer, mockData }; 