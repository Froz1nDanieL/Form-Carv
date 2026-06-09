INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '杠铃卧推', 'Barbell Bench Press', '胸部', '胸大肌', '肱三头肌,三角肌前束', '杠铃,卧推凳', '中级', '仰卧在卧推凳上，肩胛收紧，握距略宽于肩，将杠铃控制下降至胸前后推起。', '下放过快、肩膀前顶、臀部离凳、手腕过度后折'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '杠铃卧推');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '哑铃卧推', 'Dumbbell Bench Press', '胸部', '胸大肌', '肱三头肌,三角肌前束', '哑铃,卧推凳', '初级', '双手持哑铃仰卧，肘部自然打开，控制哑铃下降后向上推至胸部收缩。', '哑铃碰撞、下降幅度不一致、肩部耸起、核心松散'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '哑铃卧推');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '上斜哑铃卧推', 'Incline Dumbbell Bench Press', '胸部', '上胸', '肱三头肌,三角肌前束', '哑铃,上斜凳', '中级', '将训练凳调至上斜角度，哑铃从上胸两侧推起，保持肩胛稳定。', '凳子角度过大、推成肩推、肘部过度外展、下放失控'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '上斜哑铃卧推');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '高位下拉', 'Lat Pulldown', '背部', '背阔肌', '肱二头肌,斜方肌下束', '高位下拉器', '初级', '坐稳并固定大腿，胸口上提，将把手拉向上胸，再控制还原。', '身体后仰过多、用手臂硬拉、耸肩、还原过快'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '高位下拉');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '坐姿划船', 'Seated Cable Row', '背部', '中背部', '背阔肌,肱二头肌,后三角', '绳索划船器', '初级', '坐姿保持躯干稳定，先收肩胛再拉手柄至腹部，慢速回放。', '圆背、借力后仰、肩胛不参与、手腕弯曲'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '坐姿划船');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '哑铃推举', 'Dumbbell Shoulder Press', '肩部', '三角肌', '肱三头肌,上胸', '哑铃', '中级', '坐姿或站姿持哑铃于肩侧，核心收紧，向上推至手臂接近伸直。', '腰椎过度反弓、哑铃路径不稳、耸肩、下放过低导致肩部不适'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '哑铃推举');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '哑铃侧平举', 'Dumbbell Lateral Raise', '肩部', '三角肌中束', '斜方肌', '哑铃', '初级', '手持哑铃微屈肘，从身体两侧抬至接近肩高，控制下放。', '借力甩动、耸肩、重量过大、手腕高于肘部太多'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '哑铃侧平举');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '杠铃深蹲', 'Barbell Back Squat', '腿部', '股四头肌', '臀大肌,腘绳肌,核心', '杠铃,深蹲架', '高级', '杠铃置于上背，双脚稳定站立，屈髋屈膝下蹲后发力站起。', '膝盖内扣、腰背松散、脚跟离地、深度失控'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '杠铃深蹲');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '腿举', 'Leg Press', '腿部', '股四头肌', '臀大肌,腘绳肌', '腿举机', '初级', '坐入腿举机，双脚踩稳平台，控制下降到合适深度后推回。', '膝盖锁死、臀部离垫、下降过深导致骨盆翻转、膝盖内扣'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '腿举');

INSERT INTO exercise (name_zh, name_en, category, primary_muscle, secondary_muscles, equipment, difficulty, instructions, common_mistakes)
SELECT '绳索下压', 'Cable Triceps Pushdown', '手臂', '肱三头肌', '前臂', '绳索器械', '初级', '站姿握住绳索或直杆，肘部固定在身体两侧，向下伸肘至手臂伸直。', '肘部前后移动、身体下压借力、耸肩、回放过快'
WHERE NOT EXISTS (SELECT 1 FROM exercise WHERE name_zh = '绳索下压');
