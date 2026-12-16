// Standalone script. Run setup once in the intended owner account. Deploy as owner, POST only.
const headers = {
  "Feedback": [
    "Mã",
    "Thời gian",
    "Nguồn",
    "Loại",
    "Dễ dùng",
    "Hào hứng",
    "Độ tuổi",
    "Tự chơi",
    "Ghi nhớ",
    "Nội dung"
  ],
  "Bug Reports": [
    "Mã",
    "Thời gian",
    "Nguồn",
    "Nhóm lỗi",
    "Mô tả",
    "Màn hình / bài",
    "Phiên bản",
    "Hệ điều hành",
    "Trình duyệt",
    "Khung nhìn",
    "Ưu tiên",
    "Trạng thái"
  ],
  "Feature Requests": [
    "Mã",
    "Thời gian",
    "Nguồn",
    "Chủ đề",
    "Ý tưởng",
    "Ưu tiên",
    "Trạng thái"
  ],
  "Action Items": [
    "Công việc",
    "Mã phản hồi",
    "Phụ trách",
    "Ưu tiên",
    "Trạng thái",
    "Hạn xử lý",
    "Ghi chú"
  ]
};
const topics = {
  bug: ["Video","Âm thanh","Chậm, giật lag","Giao diện","Mini game","Tiến trình","Lỗi khác"],
  idea: ["Bài học mới","Mini game mới","Trang phục Miu","Giọng đọc","Độ khó","Chủ đề an toàn","Ý tưởng khác"]
};

function setup() {
  const props = PropertiesService.getScriptProperties();
  const id = props.getProperty('book');
  const book = id ? SpreadsheetApp.openById(id) : SpreadsheetApp.create('SmartSteps – Hộp thư của Miu');
  if (!id) props.setProperty('book',book.getId());
  console.log(book.getUrl());
  book.setSpreadsheetTimeZone('Asia/Ho_Chi_Minh');
  book.setSpreadsheetLocale('en_US');
  const dash = book.getSheets()[0];
  if (!id || (!book.getSheetByName('Dashboard') && !dash.getLastRow())) dash.setName('Dashboard');
  for (const [name, labels] of Object.entries(headers)) {
    const tab = book.getSheetByName(name) || book.insertSheet(name);
    const row = tab.getRange(1,1,1,labels.length);
    if (tab.getLastRow() && row.getValues()[0].join('|') !== labels.join('|')) throw Error(name);
    row.setValues([labels]).setBackground('#164761').setFontColor('white').setFontWeight('bold');
    tab.setFrozenRows(1);
    tab.setRowHeight(1,36);
    tab.setColumnWidths(1,labels.length,148);
    tab.setColumnWidth(1,285);
    tab.getRange(2,1,tab.getMaxRows()-1,labels.length).setWrap(true);
    if(name !== 'Action Items') tab.getRange('B2:B').setNumberFormat('dd/mm/yyyy hh:mm');
    labels.forEach((label,index)=>{
      if(['Nội dung','Mô tả','Ý tưởng','Ghi chú'].includes(label)) tab.setColumnWidth(index+1,370);
      const list = label==='Ưu tiên'?['Cao','Vừa','Thấp']:label==='Trạng thái'?['Mới','Đang xử lý','Đã xong','Tạm hoãn']:null;
      if(list) tab.getRange(2,index+1,tab.getMaxRows()-1,1).setDataValidation(SpreadsheetApp.newDataValidation().requireValueInList(list).build());
    });
  }
  const d = book.getSheetByName('Dashboard');
  d.setHiddenGridlines(true).setColumnWidths(1,5,155).setColumnWidth(1,190);
  d.getRange('A1:E1').merge().setValue('SMARTSTEPS    /    HỘP THƯ CỦA MIU');
  d.getRange('A3:E3').setValues([['Tổng lượt gửi','Dễ dùng / 5','Hào hứng / 5','Báo lỗi','Đề xuất']]);
  d.getRange('A4:E4').setFormulas([['=COUNTA(Feedback!A2:A)+D4+E4','=IFERROR(AVERAGE(Feedback!E2:E),"—")','=IFERROR(AVERAGE(Feedback!F2:F),"—")',"=COUNTA('Bug Reports'!A2:A)","=COUNTA('Feature Requests'!A2:A)"]]).setBackground('#e1f5ee').setFontSize(16);
  d.getRange('B4:C4').setNumberFormat('0.00');
  d.getRange('A6:E6').setValues([['Nhóm lỗi','Lượt báo','','Chủ đề','Lượt đề xuất']]);
  d.getRange('A7:E13').setValues(topics.bug.map((s,i)=>[s,"=COUNTIF('Bug Reports'!D2:D,A"+(i+7)+")",'',topics.idea[i],"=COUNTIF('Feature Requests'!D2:D,D"+(i+7)+")"]));
  d.getRange('A15:E15').setValues([['Điểm dễ dùng','Lượt đánh giá','','Loại','Lượt gửi']]);
  d.getRange('A16:E20').setValues([1,2,3,4,5].map(n=>[n,'=COUNTIF(Feedback!E2:E,A'+(15+n)+')','',['Đánh giá','Câu chuyện'][n-1]||'',n<=2?'=COUNTIF(Feedback!D2:D,D'+(15+n)+')':'']));
  d.setRowHeights(1,20,31);
  for (const r of [1,3,6,15]) d.getRange(r,1,1,5).setBackground(r===3?'#08796f':'#164761').setFontColor('white').setFontWeight('bold');
  if(!d.getCharts().length) ['A6:B13','D6:E13'].forEach((range,i)=>d.insertChart(d.newChart().asBarChart().addRange(d.getRange(range)).setNumHeaders(1).setOption('title',i?'Đề xuất theo chủ đề':'Báo lỗi theo nhóm').setOption('width',720).setPosition(22+21*i,1,0,0).build()));
  SpreadsheetApp.flush();
  console.log(d.getRange('A4:E4').getDisplayValues());
}

function clean_(v, max) {
  if (typeof v !== 'string' || v.length > max) throw Error('invalid');
  const s = v.trim();
  return /^[=+@-]/.test(s) ? "'" + s : s;
}

function choice_(options, value) {
  if (!options.includes(value)) throw Error('invalid');
  return value;
}

function record_(data) {
  const {id, source, kind, topic, note, area, device} = data;
  if (typeof id !== 'string' || !/^[a-f0-9]{32}$/.test(id)) throw Error('invalid');
  const base = [id, new Date(), choice_(['profile','settings','family','island'],source)];
  const text = clean_(note, 1000);
  if (kind === 'rating') {
    return ['Feedback', [...base, 'Đánh giá', choice_([1,2,3,4,5],data.ease),
      choice_([1,2,3,4,5],data.joy), choice_(['Dễ quá','Vừa sức','Khó quá'],data.fit),
      choice_(['Tự chơi','Cần giúp','Chưa rõ'],data.solo),choice_(['Có','Chưa','Chưa rõ'],data.recall),text]];
  }
  if (kind === 'story' && text) return ['Feedback',[...base,'Câu chuyện','','','','','',text]];
  if (kind === 'idea' && (topic !== 'Ý tưởng khác' || text)) {
    return ['Feature Requests',[...base,choice_(topics.idea,topic),text,'','Mới']];
  }
  if (kind === 'bug' && text) {
    const tech = device ? ['version','os','browser','size'].map(k=>clean_(device[k],40)) : ['','','',''];
    return ['Bug Reports',[...base,choice_(topics.bug,topic),text,clean_(area,80),...tech,'','Mới']];
  }
  throw Error('invalid');
}

function reply_(object) {
  return ContentService.createTextOutput(JSON.stringify(object)).setMimeType(ContentService.MimeType.JSON);
}

function doPost(e) {
  let name, row;
  try {
    if (!e.postData || e.postData.contents.length > 6000) throw Error();
    [name,row] = record_(JSON.parse(e.postData.contents));
  } catch (_) { return reply_({ok:false,error:'invalid'}); }

  const lock = LockService.getScriptLock();
  if (!lock.tryLock(5000)) return reply_({ok:false,error:'busy'});
  try {
    const tab = SpreadsheetApp.openById(PropertiesService.getScriptProperties().getProperty('book')).getSheetByName(name);
    const last = tab.getLastRow();
    if (last > 1 && tab.getRange(2,1,last-1,1).createTextFinder(row[0]).matchEntireCell(true).findNext()) {
      return reply_({ok:true,id:row[0]});
    }
    const cache = CacheService.getScriptCache();
    const minute = 'm' + Math.floor(Date.now()/60000);
    const count = Number(cache.get(minute) || 0);
    if (count >= 30) return reply_({ok:false,error:'busy'});
    cache.put(minute,String(count+1),120);
    tab.appendRow(row);
    SpreadsheetApp.flush();
    return reply_({ok:true,id:row[0]});
  } catch (_) { return reply_({ok:false,error:'storage'}); }
  finally { lock.releaseLock(); }
}
