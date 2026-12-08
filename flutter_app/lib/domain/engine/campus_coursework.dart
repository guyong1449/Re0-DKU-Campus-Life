part of 'campus_catalog.dart';

const campusCoursework = <String, ({CampusCopy first, CampusCopy second, CampusCopy classroom})>{
  'ARHU101': (
    first: ("Underline three words that back up one reading", "从句子里划出三个撑得起这种解读的词"),
    second: ("Sketch a second plausible reading of the passage", "给同一段文字再写一种说得通的读法"),
    classroom: ("We only find out who wrote the letter at the very end; flipping back to the opening greeting, the polite phrasing hits completely differently.", "读到信尾才知道写信人是谁，翻回去重看开头那句客套话，味道瞬间全变了"),
  ),
  'ARHU102': (
    first: ("Spot three moments that easily invite misreading", "标出三处最容易让人误读的细节"),
    second: ("Compare two cuts of the same scene", "对比同一个场景的两个不同版本"),
    classroom: ("Same hallway clip played twice—footsteps the first time, a lunch bell the second—and the class immediately invents two totally different stories.", "同一段走廊镜头放了两遍，第一遍配脚步声，第二遍换午休铃，大家当场脑补出两个完全不同的故事"),
  ),
  'BIOL110': (
    first: ("Sketch the four phases of mitosis with chromosome counts", "画出有丝分裂四个时期并标出染色体数"),
    second: ("Compare plant and animal cells under the microscope", "在显微镜下记录动、植物细胞结构的异同"),
    classroom: ("When it’s my turn at the microscope, the onion slide is just a blur of white until the professor nudges the focus knob and the cell walls snap into view.", "轮到我看洋葱切片时视野里一片白，教授帮我轻拧了一下调焦旋钮，细胞壁一下就清楚了"),
  ),
  'CCORE101': (
    first: ("Trace one trade route and mark its starting port", "画一条贸易路线并标出起点港口"),
    second: ("Cross-check one historical claim against two data points", "拿两条史料数据核对同一个说法"),
    classroom: ("We trace tea shipments off an old port manifest, and before long our pencil lines run right off the edge of the textbook map.", "沿着老港口的货单追踪茶叶去向，铅笔线画着画着就冲出了课本地图的边界"),
  ),
  'CCORE201': (
    first: ("Compare the denominators behind two health charts", "对比两张健康调查图各自用的分母"),
    second: ("Add one concrete piece of evidence to the water-use proposal", "给小组的用水方案补上一条硬证据"),
    classroom: ("The professor covers the titles of two health charts and asks us to guess; once revealed, one counts raw headcount and the other shows rates, and half the hands quietly drop.", "教授盖住两张健康图的标题让大家猜，揭开一看一张算人数、一张算比例，刚才举的手默默放下一半"),
  ),
  'CCORE202': (
    first: ("Write the strongest case for an opposing view from discussion", "替讨论里持反对意见的同学写一句最有说服力的理由"),
    second: ("Add an affected stakeholder’s voice to the group proposal", "给小组提案补上受影响一方的视角"),
    classroom: ("Midway through debating dining-hall queues, we have to swap sides—one minute I’m arguing for people rushing to class, the next for someone who’s waited ten minutes.", "讨论食堂排队规则聊到一半突然互换立场，刚替赶早八的人说完，立马得替排了十分钟队的同学想理由"),
  ),
  'CHEM110': (
    first: ("Balance Fe burning in O₂ and track the oxidation states", "配平铁在氧气中燃烧的方程式并标出化合价变化"),
    second: ("Calculate the pH of 0.10 mol/L acetic acid (Ka = 1.8×10⁻⁵)", "算一下 0.10 mol/L 醋酸溶液的 pH（Ka = 1.8×10⁻⁵）"),
    classroom: ("Slipping a sheet of white paper under the flask finally shows the faint pink tint my lab partner kept swearing was there.", "滴定时往锥形瓶底下垫了张白纸，我这才看清搭档念叨半天的那抹淡粉色"),
  ),
  'CS101': (
    first: ("Write a loop to sum 1 to 100 and print the total", "写个循环求 1 到 100 的和并打印出来"),
    second: ("Run binary search on a sorted array and count comparisons", "在有序数组里写二分查找并数一下比较次数"),
    classroom: ("We try predicting a loop’s final output and I’m off by one, so the professor steps through just the last iteration on the projector.", "课上猜循环最后会打印什么，我少算了一轮，教授干脆把最后一次迭代单步跑给我们看"),
  ),
  'CS201': (
    first: ("Write a single-pass function to get a linked list’s length", "写个只遍历一遍的链表求长度函数"),
    second: ("Trace every swap of quicksort on [3, 1, 2]", "手推一遍快排处理 [3, 1, 2] 时的每次交换"),
    classroom: ("The professor borrows three meal cards from the front row to demo a queue—first card in, first card back.", "讲队列时教授借了前排三张校园卡当道具，谁先交上去就谁先拿回来，一眼就懂"),
  ),
  'CS203': (
    first: ("Draw the complete graph K3 and label each vertex degree", "画出三点完全图 K3 并标出每个顶点的度数"),
    second: ("Verify De Morgan’s laws with a truth table", "列张真值表验证德摩根律"),
    classroom: ("Two lines into a proof someone raises a counterexample; the professor hands over half the board and the whole class hunts down the hidden gap.", "证明刚写两行就有人举出反例，教授直接让出半块黑板，全班顺着那个例子一起找漏洞"),
  ),
  'CS204': (
    first: ("Sketch a two-level decision tree for a tiny dataset", "画一棵两层决策树"),
    second: ("Write a heuristic and check whether it is admissible", "写一个启发式函数并判断它满不满足可采纳性"),
    classroom: ("Two groups get the same maze—we’re still celebrating finding the exit while the table next door is already counting who took fewer steps.", "两组拿到同一张迷宫图，我们刚高兴找到出口，隔壁组已经在比谁走的步数更少"),
  ),
  'CS205': (
    first: ("Compute 0x1F shifted left by two bits by hand", "手算 0x1F 左移两位的结果"),
    second: ("Write −5 in two’s complement binary", "写出 -5 的补码二进制表示"),
    classroom: ("We split an integer into raw bytes and the hex on the projector looks backwards until someone in the front row blurts out little-endian.", "把一个整数拆成字节投影出来，顺序看着全是反的，前排终于有人反应过来是小端序"),
  ),
  'CS208': (
    first: ("Compute one point’s perspective projection by hand", "手算一个三维点的透视投影坐标"),
    second: ("Write a transform matrix that rotates the camera east", "写一条把相机视线转向东边的变换矩阵"),
    classroom: ("The professor kills one light while rotating the teapot model, and watching the spout finally makes it obvious which way the highlight moves.", "旋转茶壶模型时教授故意关掉一盏灯，大家盯着壶嘴，这才看清高光到底跟着哪边走"),
  ),
  'CS303': (
    first: ("Label the search intent behind three sample queries", "给三个搜索词各自标出查询意图"),
    second: ("Calculate one term’s TF-IDF score by hand", "手算一个词的 TF-IDF 权重"),
    classroom: ("Everyone searches the same word and swaps result lists, then spends ten minutes arguing over which link actually deserves to sit on top.", "全班搜同一个词再互换结果，到底哪条最该排第一，大家争了足足十分钟"),
  ),
  'CS306': (
    first: ("Trace three processes through a round-robin queue", "手推三个进程在时间片轮转队列里的执行顺序"),
    second: ("Mark where two threads block on the same lock", "标出两条线程同时卡在同一把锁上的位置"),
    classroom: ("Three of us line up at the front—say one sentence, walk to the back—and by my second turn round-robin scheduling clicks completely.", "叫了三个人在讲台前排队，每人说一句就绕到队尾，轮到我第二次开口时时间片轮转彻底秒懂"),
  ),
  'CS307': (
    first: ("Sketch a class diagram for the checkout module", "画出下单模块的类图"),
    second: ("Write three edge-case tests for price calculation", "给计价逻辑补三个边界测试用例"),
    classroom: ("We pick a function name nobody could decipher, rename it, and swap code again—this time nobody has to lean over and explain what it does.", "挑了个连搭档都看不懂的函数名重命名后再互换代码，这回总算不用隔着桌子喊解释了"),
  ),
  'CS308': (
    first: ("Derive an upper bound on merge-sort comparisons", "推导归并排序比较次数的上界"),
    second: ("Mark Dijkstra’s chosen vertex in each round", "在图上标出 Dijkstra 每轮选出的最近点"),
    classroom: ("We benchmark two sorting algorithms—the group that crushed tiny arrays quietly redraws its plot once the input size scales up.", "课上拿秒表比两种排序，小数组跑得飞快的那组把输入规模一拉大，默默重画了曲线"),
  ),
  'CS309': (
    first: ("Compute MSE across three sample predictions", "手算三个样本的均方误差（MSE）"),
    second: ("Work through one gradient-descent update by hand", "手推一步梯度下降参数更新"),
    classroom: ("Our model hits 100% accuracy on the first try; the professor asks where the test set came from, and we quietly scroll up to redo the split.", "模型第一次就跑出满分，教授随口问测试集怎么分的，我们翻回上面一格代码默默重切数据"),
  ),
  'CS310': (
    first: ("Define primary and foreign keys for a student table", "给学生选课表设计主键和外键"),
    second: ("Flag the redundant columns in two enrollment rows", "标出两行选课记录里的冗余字段"),
    classroom: ("We join two lost-and-found tables and miss one condition—suddenly a single cafeteria umbrella has seventeen owners.", "拿失物招领表练 JOIN，漏写一个连接条件，食堂捡到的一把伞瞬间多出十七个主人"),
  ),
  'CS311': (
    first: ("Label the application-layer headers of an HTTP request", "标出一个 HTTP 请求里的应用层头部字段"),
    second: ("Sketch the packet sequence of a TCP three-way handshake", "画出 TCP 三次握手的报文交互顺序"),
    classroom: ("Front row passes paper packets and the back row sends ACKs—when one slip gets dropped in the middle, we watch a live retransmission unfold.", "前排传纸条、后排回确认，中间故意截掉一张，全班第一次肉眼看见什么叫超时重传"),
  ),
  'CS320': (
    first: ("List three fault-injection points in a service", "列出服务里三处可以做故障注入的点"),
    second: ("Sketch a fault tree for the login flow", "给登录流程画一棵故障树"),
    classroom: ("We hand our freshly fixed app to a classmate and the very first thing they tap is Cancel—straight onto our test checklist.", "把刚修好的程序给同桌试，人家第一下就点了取消，这条路径立马被我们补进测试清单"),
  ),
  'CS401': (
    first: ("Weigh the replica-count trade-off for a web service", "写一份网站副本数取舍的分析"),
    second: ("Decide whether a billing service fits in one region", "判断计费服务适不适合只部署在单个区域"),
    classroom: ("We split a request queue across three servers on the board; the professor erases one node and the other two lines immediately snowball.", "白板上把请求队列分给三个服务节点，教授随手擦掉一个，剩下两队眼看着就排长了"),
  ),
  'CS403': (
    first: ("Write a small postfix expression evaluator", "写一个后缀表达式求值器"),
    second: ("Sketch the AST for a simple while loop", "画出一个 while 循环的抽象语法树（AST）"),
    classroom: ("Two groups parse the same parenthesized expression into two different trees and get two answers—the cleanest intro to operator precedence.", "同一句带括号的表达式画出了两棵树、算出两个数，顺理成章引出运算符优先级"),
  ),
  'CS404': (
    first: ("Trace the carry delay through a ripple-carry adder", "算一下行波进位加法器的进位延迟"),
    second: ("Label the registers and buses used in instruction fetch", "标出取指阶段用到的寄存器和总线"),
    classroom: ("There’s a bubble left blank in the pipeline diagram, and the professor waits for us to spot which instruction is still waiting on data before drawing the next cycle.", "流水线图里故意空了一拍，教授等我们找出哪条指令还在等数据才肯往下画"),
  ),
  'CS405': (
    first: ("Outline three steps to poll a sensor in the main loop", "写出主循环里读取传感器的三个步骤"),
    second: ("Explain who clears the interrupt flag and when", "写清中断服务里由谁、在什么时候清标志位"),
    classroom: ("We wire a physical button to the board and one gentle tap increments the counter three times—nobody ever forgets debouncing after that.", "给开发板接上实体按键，轻轻按一下计数跳了三下，这下“消抖”两个字再也不用死背了"),
  ),
  'CS406': (
    first: ("Check De Morgan’s law with a truth table", "用真值表验证德摩根律"),
    second: ("Write the logical negation of 'all students pass'", "写出“所有学生都及格”的逻辑否定"),
    classroom: ("We write a safety invariant for an elevator controller, and the group next door tweaks one initial state and immediately hands back a counterexample.", "刚给电梯控制器写完一条安全性质，隔壁组只改了一个初始状态就找出反例"),
  ),
  'EAP101A': (
    first: ("Interview a classmate on home vs. class languages and summarize one contrast", "采访同学在家和课堂上的语言习惯，用英语总结一处差异"),
    second: ("Quote one interview line and explain what triggers the language switch", "从采访里挑一句原话，说说对方通常在什么场合切换语言"),
    classroom: ("Talking about how we speak at home, a classmate slips into dialect mid-story and the teacher asks him to keep that exact line in his draft.", "聊起在家怎么说话，有同学讲着讲着蹦出一句方言，老师特意让他把那句原话留进稿子里"),
  ),
  'EAP101B': (
    first: ("Compare two learners’ language motivations with one example each", "对比两位同学学外语的动机，各自举一个例子"),
    second: ("Revise a short paragraph on learning English using peer feedback", "照着同伴的反馈改写一段关于学英语动力的短文"),
    classroom: ("We project an interview quote next to our summary, and by line three the interviewee laughs and says, “I definitely wasn’t that sure.”", "把采访原话和我们写的摘要并排投出来，刚读到第三行，受访同学就笑着喊停：“我当时可没说得这么笃定。”"),
  ),
  'EAP102A': (
    first: ("Transcribe three class notes and tag each source", "整理三条课堂笔记并标清来源"),
    second: ("Capture one everyday cultural detail in two sentences", "用两句话记下一件日常里的文化小细节"),
    classroom: ("We start with how people host guests in their dorms—four classmates give four different habits, and everyone grabs one for field notes.", "拿宿舍里怎么招呼客人开场，四个人说出四种完全不同的习惯，大家各挑一种写进观察笔记"),
  ),
  'EAP102B': (
    first: ("Rewrite the opening sentence of a paragraph for clarity", "把一段文字的首句改写得更清楚"),
    second: ("List three contrasts with one sharp sentence each", "列出三个对比点，每个各写一句"),
    classroom: ("Reading my field notes to someone who missed the event, their very first question lands right on the context I forgot to include.", "把现场笔记念给没去活动的同桌听，对方张口问的第一个问题正好戳中我漏掉的背景"),
  ),
  'ECON101': (
    first: ("Compare how two incentive schemes shift behavior", "对比两种激励机制会怎么影响大家的选择"),
    second: ("Sketch a supply-and-demand graph with a price ceiling", "画一张带价格上限的供需曲线图"),
    classroom: ("The professor polls who’d still buy milk tea if it went up by one yuan, then immediately follows up: “What if the shop next door raises prices too?”", "教授先问奶茶涨一块还会不会买，大家刚举完手，她紧接着追问：“那隔壁店也涨呢？”"),
  ),
  'ELECTIVE': (
    first: ("Write a 300-word reading response", "写一段 300 字左右的读书随笔"),
    second: ("Do a close reading on one passage that stood out", "挑一段最有感触的文字做细读"),
    classroom: ("Everyone brings one line from the reading they want to question, and a single page sends the seminar in four different directions.", "讨论前每人从材料里挑一句最想问的话，同一页纸愣是聊出了好几个方向"),
  ),
  'IS205': (
    first: ("Turn a pop-science headline into a testable hypothesis", "把一条科普爆款标题改写成可检验的假设"),
    second: ("Summarize a paper’s claim and missing evidence in four lines", "用四句话概括论文结论和它缺少的证据"),
    classroom: ("Reading a journal paper together, the professor circles the sample size and control group in Methods, then has us flip to Results to match every number.", "带着读期刊论文时，教授圈出方法里的样本量和对照组，让大家翻到结果部分逐个对数字"),
  ),
  'MATH101': (
    first: ("Find the critical points of f(x) = x³ − 3x and check monotonicity", "求 f(x) = x³ − 3x 的驻点并判断单调区间"),
    second: ("Estimate ∫₀² x² dx with four left-endpoint rectangles", "把 [0, 2] 四等分，用左端点矩形估算 x² 的定积分"),
    classroom: ("We point out the steepest stretch on a photo of a ramp, then zoom way in until the curve looks straight and slope clicks.", "先在坡道照片上指哪一段最陡，再把那一小截不断放大，斜率的感觉一下就出来了"),
  ),
  'MATH105': (
    first: ("Find a so the piecewise function is continuous at x = 2", "求参数 a，让分段函数在 x = 2 处连续"),
    second: ("Use derivatives to find the local extrema of f(x) = x³ − 3x", "用导数求 f(x) = x³ − 3x 的极大值和极小值"),
    classroom: ("The professor sketches a curve with a tiny hole at x = 2—we check the left and right limits first, then figure out what value patches the gap.", "白板上画了条带空心断点的小曲线，大家先算左右极限，再一起填上刚好能让它连起来的那个值"),
  ),
  'MATH201': (
    first: ("Find the tangent plane to f(x, y) = x²y at (1, 2)", "求 f(x, y) = x²y 在点 (1, 2) 处的切平面"),
    second: ("Compute the directional derivative along (1, 1)", "用方向导数算沿向量 (1, 1) 的变化率"),
    classroom: ("We trace routes up a contour map—turns out the straightest path to the summit is also the most brutal climb.", "对着等高线图各画一条上山路线，画完发现最直的那条刚好也是最陡、最累人的"),
  ),
  'MATH202': (
    first: ("Give two 3×3 matrices where AB ≠ BA", "举两个三阶矩阵说明 AB ≠ BA"),
    second: ("Find the eigenvalues and eigenvectors of matrix A", "求矩阵 A 的特征值和特征向量"),
    classroom: ("Two arrows stay frozen on the grid paper, yet the moment we switch bases, both coordinate pairs beside them completely change.", "方格纸上的两个箭头一动没动，换了组基底后，旁边标着的坐标数却全变了"),
  ),
  'MATH203': (
    first: ("Prove continuity directly from the ε–δ definition", "用 ε-δ 极限定义证明函数连续"),
    second: ("Evaluate ∫ x eˣ dx using integration by parts", "用分部积分算一下 ∫ x eˣ dx"),
    classroom: ("Each table gets the same limit with a stricter error bound; swapping drafts finally shows why δ has to shrink with ε.", "每组拿到同一个极限和更苛刻的误差要求，互换草稿才看清为什么邻域得跟着缩"),
  ),
  'MATH206': (
    first: ("Find the distribution of the sum of two dice", "算一下同时掷两枚骰子点数之和的分布"),
    second: ("Rewrite a Bayes problem in terms of conditional probability", "用条件概率把一道贝叶斯题重新理顺"),
    classroom: ("A bag of colored beans goes around the room, and the back row refuses to calculate anything until we settle one thing: with or without replacement?", "装满彩色豆子的袋子传了一圈，后排坚持先问清楚一个前提再动笔：抽完放不放回去？"),
  ),
  'MATH301': (
    first: ("List every outcome in the sample space", "列出样本空间里的全部可能结果"),
    second: ("Compute the probability of the union of two events", "求两个事件并集的概率"),
    classroom: ("Two rows flip coins—some people see the first toss while others only know the rules, so we write down exactly what each side knows.", "相邻两排轮流抛硬币，有人知道前排结果、有人只知道规则，先把各自掌握的信息列出来再算"),
  ),
  'MATH302': (
    first: ("Run three steps of Newton’s method for √2", "用牛顿法迭代三次估算 √2"),
    second: ("Compare midpoint and trapezoid rules on one integral", "对比中点法和梯形法算同一个积分的误差"),
    classroom: ("We cut floating-point precision in half—the first few rows still match, then scroll down and the two columns drift completely apart.", "把迭代代码的小数精度砍掉一半，头几行还对得上，往下一翻两列数字就越飘越远"),
  ),
  'MATH303': (
    first: ("Solve y'' + y = 0 explicitly", "求 y'' + y = 0 的显式通解"),
    second: ("Sketch the solution’s phase-plane trajectory", "画出这个解在相平面里的轨迹"),
    classroom: ("Same differential equation, three initial conditions—we guess where the trajectories head before the phase portrait lights up on screen.", "同一个方程换三组初值，先猜轨迹往哪儿拐，再把相图投出来对答案"),
  ),
  'MATH306': (
    first: ("Find all quadratic residues mod 11", "找出模 11 下的所有二次剩余"),
    second: ("Verify Fermat’s little theorem mod 17", "用模 17 验证一下费马小定理"),
    classroom: ("The professor writes a massive power on the board—while everyone reaches for calculators, the front row is asked to list just the first six remainders.", "黑板上写了个大得吓人的幂，大家刚想掏计算器，教授先让第一排把前六个余数写出来"),
  ),
  'MATH307': (
    first: ("Split 1 / (z² − 1) into partial fractions", "把 1 / (z² − 1) 拆成部分分式"),
    second: ("Confirm that z = 1 is a simple pole", "验证 z = 1 是一阶简单极点"),
    classroom: ("We map a tiny grid through a conformal transform—every square bends into curves, yet the corners still meet at crisp right angles.", "把复平面上的小方格做完共形映射，线条全弯了，可每个交角依然保持直角"),
  ),
  'MATH308': (
    first: ("Find the supremum on a closed interval", "写出闭区间上的上确界"),
    second: ("Give a set whose infimum is never attained", "举一个取不到下确界的例子"),
    classroom: ("Every time someone says “close enough,” the professor hands them the chalk—turns out those two words take two full lines to nail down.", "只要有人脱口而出“足够接近”，教授就把粉笔递过去，轮到我才发现这四个字得写两行才能说严密"),
  ),
  'MATH317': (
    first: ("Price a European option on a binomial tree", "用二叉树给欧式期权定价"),
    second: ("Compute annualized volatility from log returns", "根据对数收益率算年化波动率"),
    classroom: ("We overlay two return curves with nearly identical averages—it’s the ugly drawdowns that make everyone hesitate.", "把两条收益曲线叠在一起，平均收益差不多，真正让人犹豫的还是大跌那几天"),
  ),
  'MATH401': (
    first: ("Write out the nonzero multiplication group mod 7", "写出模 7 的非零乘法群"),
    second: ("List the order of every element in the group", "列出群里每个元素的阶"),
    classroom: ("We number the corners of a paper square—flip then rotate vs. rotate then flip land the labels in completely different spots.", "给正方形纸片四个角编上号，先翻再转和先转再翻，最后角上的数字落在了不同位置"),
  ),
  'MATH403': (
    first: ("Check that u = sin(x − t) satisfies the wave equation", "验证 u = sin(x − t) 满足波动方程"),
    second: ("Sketch the superposition of two initial wave profiles", "画出两组初始波形叠加后的样子"),
    classroom: ("We swap the boundary temperatures on a metal bar and replay the heat simulation—this time the back row nails the steady-state curve.", "换掉金属条两端的边界温度重放热传导动画，这回后排一下猜中了稳态曲线"),
  ),
  'MATH404': (
    first: ("Simulate first-passage times for a 1D random walk", "模拟一维随机游走的首达时间"),
    second: ("Apply Itô’s lemma to f(x) = x²", "对 f(x) = x² 应用伊藤引理"),
    classroom: ("Everyone simulates a day at the cafeteria—slow down just one counter for a few minutes and the lunch queue stretches out the door.", "全班各自模拟一天的食堂排队，只要有一个窗口偶尔慢一点，午饭高峰的队尾就排出去老远"),
  ),
  'MATH405': (
    first: ("Derive the closed-form solution for ridge regression", "推导岭回归的闭式解"),
    second: ("Prove that the L2 norm is convex", "证明 L2 范数是凸函数"),
    classroom: ("We decompose a campus photo into a matrix and add singular values back one by one, betting on which rank makes the library recognizable.", "把校园照片拆成矩阵做 SVD，逐个加回奇异值，大家打赌第几个开始能认出图书馆"),
  ),
  'MATH406': (
    first: ("Build an exponential model for single-sided printing", "给单面打印用量建个指数模型"),
    second: ("Fit the model parameters from sample data", "用采样数据拟合模型参数"),
    classroom: ("Modeling shuttle wait times goes smoothly until someone raises a hand and asks what happens to the queue on rainy days.", "给校车候车时间建模算得挺顺，直到有人举手问：那下雨天的数据怎么办？"),
  ),
  'MATH407': (
    first: ("Locate the event horizon in the Schwarzschild metric", "求史瓦西度规下的事件视界"),
    second: ("Compute the gravitational redshift for a static observer", "算静态观测者的引力红移因子"),
    classroom: ("Comparing clocks along two trajectories feels abstract until we actually trace each worldline on the spacetime diagram.", "比两条路径上的时钟读数一开始很抽象，自己在时空图上把世界线描出来一下就通了"),
  ),
  'MATH408': (
    first: ("Compute the Gaussian curvature of a sphere", "算一下球面的高斯曲率"),
    second: ("Derive the geodesic equations on a cylinder", "推导圆柱面上的测地线方程"),
    classroom: ("We trace the straightest paths we can on a globe—two routes leaving the equator in parallel still collide at the north pole.", "在球面上尽量画直线，两个人从赤道平行出发，走到北极居然又碰头了"),
  ),
  'MATH409': (
    first: ("Show that an open disk is an open set", "证明平面上的开圆盘是开集"),
    second: ("Construct a ray that meets a curve in two points", "构造一条与曲线相交于两点的射线"),
    classroom: ("Each table gets a loop of string to twist into six shapes, then argues over which ones can morph into each other without scissors.", "每组发了根绳圈摆出六种形状，大家争着说清哪些不用剪断就能互相变过去"),
  ),
  'MATH411': (
    first: ("Simulate ten price paths and compare their endpoints", "模拟十条价格路径并对比终点分布"),
    second: ("Price a European call with two different step sizes", "换两种时间步长给欧式看涨期权估值"),
    classroom: ("Five simulated price paths start from the exact same dot, and lining up a ruler at the end shows just how far apart they spread.", "从同一点画出五条随机价格路径，在末端拿尺子一比，五个终点能拉开这么大差距"),
  ),
  'MATH412': (
    first: ("Check boundedness of an operator on C[0, 1]", "检验 C[0, 1] 上给定算子的有界性"),
    second: ("Prove a self-adjoint operator has real eigenvalues", "证明自伴算子的特征值都是实数"),
    classroom: ("We start with ordinary projections in the plane; switching to function spaces, the exact same distance formula still does the heavy lifting.", "先从普通平面上的投影讲起，换成函数空间后，黑板上算距离的那套路居然原封不动照样管用"),
  ),
  'MATH413': (
    first: ("Find a diagonal matrix’s eigenvalues by hand and check in NumPy", "手算对角矩阵特征值并用 NumPy 对一下"),
    second: ("Rewrite a matrix-multiply loop to use FMA cleanly", "改写矩阵乘法循环来更好地利用 FMA"),
    classroom: ("Running the same numerical solver with two step sizes, the slower group gets to pin the first clean error plot on the wall.", "同一道数值题换两种步长跑，算得更慢的那组反而先把误差曲线贴上了墙"),
  ),
  'MATH414': (
    first: ("Set up a constrained QP and write its Lagrangian", "写出带约束二次规划及其拉格朗日函数"),
    second: ("Formulate an LQR problem with its Riccati equation", "写出 LQR 问题并列出对应的黎卡提方程"),
    classroom: ("We tune a controller to stop a sliding cart—the error drops fast, yet the cart still rocks back and forth twice before settling.", "调了个让小车停稳的控制器，误差是降下来了，小车却还是来回晃了两下才站住"),
  ),
  'MATH450': (
    first: ("Construct a dense subset of measure zero", "构造一个测度为零的稠密集"),
    second: ("Prove a countable union of null sets has measure zero", "证明可数个零测集的并集仍是零测集"),
    classroom: ("We cover every rational in an interval with tiny neighborhoods—the board fills up, yet the total length can still be squeezed as small as we want.", "给区间里的每个有理数套上一小段开区间，黑板快写满了，总长度却还能压得任意小"),
  ),
  'PE': (
    first: ("Sketch the badminton court and mark singles sidelines", "画出羽毛球场地线并标清单打边线"),
    second: ("Rally twenty clears in a row and note any misses", "连打二十拍高远球并记下失误原因"),
    classroom: ("Pairing up for serves—one hits while the other tracks landing spots—switching roles finally shows which corner I keep drifting toward.", "发球练习两人一组，一人发、一人专看落点，换手以后我才发现自己的球老往同一边偏"),
  ),
  'PHYS121': (
    first: ("Hang weights on a cart, measure acceleration, and verify F = ma", "给小车挂砝码测加速度，验证 F = ma"),
    second: ("Sketch projectile motion and label velocity at the peak", "画出斜抛轨迹并标出最高点的速度分量"),
    classroom: ("Breaking projectile velocity into horizontal and vertical arrows on the board makes it obvious why vertical speed hits zero at the top while horizontal speed never blinks.", "教授把斜抛的速度箭头拆成水平和竖直两段，最高点竖直归零、水平不变一下就看明白了"),
  ),
  'PROJECT': (
    first: ("List three concrete deliverables for this week", "列出本周要落地的三项具体任务"),
    second: ("Leave one actionable note on a teammate’s plan", "给搭档的方案写一条能直接落地的反馈"),
    classroom: ("Every team projects the one part that still won’t run—when it’s our turn, someone in the back row has already hit the exact same bug.", "每组把还没跑通的那一块投出来，轮到我们时，后排刚好有人前两天踩过一模一样的坑"),
  ),
  'SOSC101': (
    first: ("Draft one falsifiable research hypothesis", "写一条可证伪的研究假设"),
    second: ("Frame one social topic from three distinct angles", "从三种不同视角拆解同一个议题"),
    classroom: ("Two groups phrase the same survey question slightly differently; once the responses come back side by side, the room immediately lights up.", "同一个问卷问题让两组换了种问法，收回来的结果摆在一起，教室里立刻炸开了锅"),
  ),
  'STAT101': (
    first: ("Compute mean and standard deviation for a small sample", "算一组小样本的均值和标准差"),
    second: ("Draw a boxplot for the same dataset", "给同一组数据画一张箱线图"),
    classroom: ("Splitting a survey by class flips a gap that looked obvious in the pooled numbers—we have to rethink the explanation from scratch.", "把调查数据按班级拆开重算，合并时看着很明显的差距居然反过来了，解释全得推倒重来"),
  ),
  'STAT102': (
    first: ("Compute mean and median and explain when they split apart", "算一组数据的均值和中位数，说说什么时候两者会拉得很开"),
    second: ("Plot a histogram and check whether it’s right- or left-skewed", "画张直方图，判断分布是左偏还是右偏"),
    classroom: ("Drop one sky-high salary into a wage dataset—the mean shoots up while the median barely budges.", "往工资数据里塞进一个超高收入样本，均值噌地往上跳，中位数却几乎没动"),
  ),
  'STAT301': (
    first: ("Run a two-sample t-test by hand", "手算一次两样本 t 检验"),
    second: ("Explain why a p-value is not P(H₀ is true)", "说清楚为什么 p 值不是“零假设为真的概率”"),
    classroom: ("Assuming no difference between groups, we shuffle the labels and recompute until a reference distribution builds itself right on screen.", "先假设两组没差别，反复打乱标签重算，屏幕上慢慢堆出了一张直观的参照分布图"),
  ),
  'SW1': (
    first: ("Draft a one-page problem statement for your project", "给项目写一页问题陈述"),
    second: ("Map out the first three project milestones", "列出项目最先要卡住的三个里程碑"),
    classroom: ("My first project pitch only draws two questions—what do you want to learn, and who will you talk to first?—and I walk out with my first interview lined up.", "第一次带着选题去聊，只被问了两件事：想弄清什么、打算先找谁聊，下课我就约到了第一次访谈"),
  ),
  'SW2': (
    first: ("Write brief reflections for each piece in your portfolio", "给作品集里每件成品补几句简短评注"),
    second: ("Update the work log and highlight what changed", "更新进度清单并标出改动点"),
    classroom: ("Bringing my first draft next to the latest one, the figure I rewrote the most turns out to be the clearest way to explain the whole project.", "把第一稿和最新版并排带去，原来反复大改的那张图，反倒最能讲清整个项目"),
  ),
  'WOC': (
    first: ("Split one tangled sentence in two and read it aloud", "把一句绕口的长句拆成两句再念一遍"),
    second: ("Recap a partner’s argument in under a minute", "用一分钟复述同桌的核心观点"),
    classroom: ("After a one-minute talk, listeners repeat the single takeaway they remember—and it’s surprisingly far from the point I thought I was making.", "做完一分钟发言后让听众只复述最记得的一句，大家记住的和我原本想强调的差得挺远"),
  ),
  'WOC201': (
    first: ("Cite two sources properly with page numbers", "规范引用两篇文献并标清页码"),
    second: ("Break one dense sentence into two clean ones", "把一句塞得太满的长句拆成两句清爽的"),
    classroom: ("Partners read two short op-eds with opposite stances, only to realize halfway through that both authors are citing the exact same survey.", "同桌各自读一篇立场相反的短评，读到一半才发现两边引用的居然是同一份调查"),
  ),
  'WOC202': (
    first: ("Draft a response letter addressing two reviewer comments", "写一封回复信回应两条审稿意见"),
    second: ("Tighten three paragraphs into one focused argument", "把三段论据收拢成一条更聚焦的论证"),
    classroom: ("Putting two openings of the same paper side by side—draft one promises the whole city, while draft two finally names the one street it studies.", "把同一篇论文改过的两个开头贴一起，初稿想聊整座城市，第二版总算说清只研究哪一条街"),
  ),
  'WOC211': (
    first: ("Write one crisp sentence stating a testable research gap", "用一句话点清一个可检验的研究缺口"),
    second: ("Reframe your research question around two key papers", "结合两篇核心文献重写你的研究问题"),
    classroom: ("Right after my proposal pitch, the first question is: “If you started tomorrow, where would you look for your very first piece of evidence?”", "刚讲完选题，老师张口第一句就问：“要是明天就开工，你去哪儿找第一条证据？”"),
  ),
  'WRIT': (
    first: ("Spot the main claim in a peer’s draft and flag one spot needing evidence", "找出同桌初稿的中心论点，顺手标出一处缺证据的地方"),
    second: ("Revise your opening so the guiding question is clear right away", "改一下开头第一段，让读者一眼看出你要回答什么问题"),
    classroom: ("My partner reads my opening about my grandmother and won’t stop asking about her kitchen radio—so draft two starts with that radio.", "让同桌看我的初稿，我本来想写外婆，她读完却一直追问厨房里那台老收音机，第二稿我干脆就从收音机写起"),
  ),
};

CampusCopy campusAssignment(String course, int round) {
  final work = campusCoursework[course];
  if (work == null) return ('Revisit a class example', '重做一道课堂例题');
  return round.isOdd ? work.first : work.second;
}

CampusTask campusClassTask(String course) => CampusTask(
    'classroom:$course', ('Attend $course', '上 $course'),
    campusCoursework[course]?.classroom ?? ('Attend class', '去上课'),
    'academic', 0, 0, course: course);
