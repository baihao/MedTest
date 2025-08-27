// 直接测试辅助函数
const { mockData } = require('./server');

// 模拟生成ID函数
const generateId = (collection) => {
  const maxId = Math.max(0, ...collection.map(item => item.id));
  return maxId + 1;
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

// 测试数据
const testOcrData = [
  { reportImage: 'test_report_张三_20241201.png' },
  { reportImage: 'test_report_李四_20241202.png' },
  { reportImage: 'test_report_王五_20241203.png' }
];

console.log('=== 测试OCR数据生成功能 ===');
console.log('初始数据状态:');
console.log(`OCR数据数量: ${mockData.ocrData.length}`);
console.log(`实验室报告数量: ${mockData.labReports.length}`);
console.log(`检验项目数量: ${mockData.labReportItems.length}`);

// 模拟OCR数据生成过程
console.log('\n=== 模拟OCR数据生成过程 ===');
const workspaceId = 1;
const generatedReports = [];
const generatedItems = [];

testOcrData.forEach((ocrData, index) => {
  console.log(`\n处理OCR数据 ${index + 1}: ${ocrData.reportImage}`);
  
  // 生成患者姓名
  const patientName = generatePatientNameFromImage(ocrData.reportImage);
  console.log(`患者姓名: ${patientName}`);
  
  // 生成报告时间
  const reportTime = new Date(Date.now() + Math.random() * 86400000);
  console.log(`报告时间: ${reportTime.toISOString()}`);
  
  // 生成医生姓名
  const doctorName = generateRandomDoctorName();
  console.log(`医生姓名: ${doctorName}`);
  
  // 生成医院名称
  const hospitalName = generateRandomHospitalName();
  console.log(`医院名称: ${hospitalName}`);
  
  // 创建实验室报告
  const newReport = {
    id: generateId(mockData.labReports),
    patient: patientName,
    reportTime: reportTime,
    doctor: doctorName,
    reportImage: ocrData.reportImage,
    hospital: hospitalName,
    workspaceId: workspaceId,
    ocrdataId: 1000 + index, // 模拟OCR数据ID
    createdAt: new Date(),
    updatedAt: new Date()
  };
  
  generatedReports.push(newReport);
  console.log(`生成的报告ID: ${newReport.id}`);
  
  // 生成检验项目
  const itemCount = Math.floor(Math.random() * 6) + 3; // 3-8个项目
  const reportItems = generateRandomLabReportItems(newReport.id, itemCount);
  generatedItems.push(...reportItems);
  
  console.log(`生成的检验项目数量: ${reportItems.length}`);
  reportItems.forEach(item => {
    console.log(`  - ${item.itemName}: ${item.result} ${item.unit} (参考值: ${item.referenceValue})`);
  });
});

console.log('\n=== 生成结果总结 ===');
console.log(`总共生成报告: ${generatedReports.length} 个`);
console.log(`总共生成检验项目: ${generatedItems.length} 个`);

// 验证生成的数据结构
console.log('\n=== 验证数据结构 ===');
generatedReports.forEach(report => {
  console.log(`\n报告 ${report.id}:`);
  console.log(`  患者: ${report.patient}`);
  console.log(`  医生: ${report.doctor}`);
  console.log(`  医院: ${report.hospital}`);
  console.log(`  OCR数据ID: ${report.ocrdataId}`);
  console.log(`  工作空间ID: ${report.workspaceId}`);
  
  const items = generatedItems.filter(item => item.labReportId === report.id);
  console.log(`  检验项目: ${items.length} 个`);
});
