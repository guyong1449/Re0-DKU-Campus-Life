import '../domain/engine/campus_catalog.dart';

CampusCopy? campusKeepsakeLabel(String id) =>
    _keepsakes[id] ??
    (id.startsWith('keepsake:')
        ? campusPunchlines[id.substring(9)]?.keepsake
        : null);

const _keepsakes = {
  'roommate': ('Roommate game night', '室友桌游夜'),
  'poster': ('Research poster', '研究海报'),
  'sample': ('Previous experiment notes', '旧实验记录'),
  'replicatedSample': ('Replicated lab result', '复跑验证成果'),
  'keepsake:sortRush': ('Club booth shift', '社团服务台'),
  'keepsake:micEncore': ('Open Mic soundcheck', 'Open Mic 试音'),
  'keepsake:cultureBooth': ('Culture expo stall', '文化展摊位'),
  'mentor': ('Internship mentor', '实习导师'),
  'portfolio': ('Portfolio case', '作品集案例'),
  'project': ('Personal project', '个人项目'),
  'holiday': ('Summer postcard', '暑假明信片'),
};
