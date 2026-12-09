import '../campus_story_event.dart';

import '../scheduled_story.dart';

const baySpringFireworks = ScheduledCampusStory(
  'festival:baySpringFireworks',
  ('Fireworks at Dayuwan', '大渔湾看春节烟花'),
  (
    'The trees across Dayuwan flash gold. A beat later the sound rolls across the water, and your friend tugs your sleeve: “Look, they’re starting again!”',
    '大渔湾对岸的树突然亮了一下，过了一拍，响声才从水面传过来。朋友拽拽你的袖子：“看，又要放了！”',
  ),
  ('Friend', '朋友'),
  'baySpringFireworks',
  [
    ApprovedCampusChoice(
      ('Stay by the lake for one more round', '在湖边再站一会儿，看完这一轮'),
      ('When the last sparks go out, you can hear the water again.', '最后几点火星落下去，湖边又能听见水声了。'),
      null, {'energy': 2, 'social': 2}, {}, null,
    ),
    ApprovedCampusChoice(
      ('Take a picture for the group chat', '拍一张发到群里'),
      ('The photo comes out a little blurry. Everyone still asks which spot you found.', '照片有点糊，群里还是有人问你在哪儿找到的这个位置。'),
      null, {'social': 3}, {}, null,
    ),
  ],
    cast: CampusRoleStoryCast('role:festival:baySpringFireworks:friend'),
  );
