import fs from 'node:fs';
import vm from 'node:vm';

const html=fs.readFileSync(new URL('../index.html',import.meta.url),'utf8');
const worker=fs.readFileSync(new URL('../worker/src/index.js',import.meta.url),'utf8');
const schema=fs.readFileSync(new URL('../worker/schema.sql',import.meta.url),'utf8');

function expect(condition,message){if(!condition)throw new Error(message)}

for(const [index,match] of [...html.matchAll(/<script(?:\s[^>]*)?>([\s\S]*?)<\/script>/gi)].entries()){
  if(match[1].trim())new vm.Script(match[1],{filename:`inline-${index}.js`});
}

expect(html.includes('本次需求与个人写作偏好'),'需求与偏好面板缺失');
for(const name of ['思雨','阳阳','熙雯','一西'])expect(html.includes(name),`身份缺失：${name}`);
expect(!/april/i.test(html),'页面仍出现已移除的身份');
expect(html.includes('id="collab-identity-chip"'),'顶栏的在职成员身份选择入口缺失');
expect(html.includes('const actor=collabActor();if(!actor)return openCollabIdentity();'),'首次进入的在职成员身份选择已被移除');
expect(html.includes('id="pw-gate"')&&html.includes("base+'/api/session'"),'访问密码流程缺失');
expect(html.includes('【本次人工需求】'),'本次人工需求提示缺失');
expect(html.includes('不得覆盖已确认产品事实与合规边界'),'知识库事实与合规优先边界缺失');
expect(html.includes("collabApi('/requirements/workspace'"),'跨设备工作区同步缺失');
expect(html.includes('取消生成'),'取消生成入口缺失');
expect(html.includes('max_tokens:options.maxTokens||4096'),'前端未传递输出长度');
expect(html.includes("localStorage.setItem('a3_session',data.token)"),'线上登录状态未持久保存到本机');
expect(html.includes('window.a3SessionToken'),'缺少持久会话读取与过期检查');
expect(html.includes("reasoningEffort:'minimal',stream:false"),'审核未使用已实测的低延迟非流式配置');
expect((html.match(/reasoningEffort:'minimal'/g)||[]).length>=4,'内容生成与审核未全部使用低延迟推理配置');
expect(html.includes('hfFeedbackAuditAndPatch'),'客户反馈仍未合并为一次审核与定点修改调用');
expect(html.includes('stream:options.stream===true'),'正式页没有默认使用可校验的完整响应');
expect(html.includes('const maxAttempts=allowRetry?3:1'),'本地直连没有覆盖连接、临时状态和空响应重试');
expect(worker.includes('const wantsStream=input.stream===true,maxAttempts=3'),'Worker 没有在一次点击内完成三次上游尝试');
expect(worker.includes('modelPacketText(packet).trim()'),'Worker 没有校验成功响应中的正文');
expect(worker.includes("headers.set('X-A3-Attempts'"),'Worker 没有输出实际上游尝试次数');
expect(worker.includes('30*24*60*60*1000'),'线上会话未延长为 30 天');
expect(worker.includes('expiresIn:2592000'),'登录接口返回的会话期限不正确');
expect(worker.includes('retryable.has(upstream.status)'),'Worker 缺少上游瞬时错误重试');
expect(worker.includes('520,521,522,523,524'),'Worker 未覆盖 A3 的临时渠道错误');
expect(worker.includes("reasoning_effort:reasoningEffort"),'Worker 未启用低耗时审核推理配置');
expect(!worker.includes('upstream.arrayBuffer()'),'Worker 仍在完整缓存模型响应');
expect(worker.includes("path[0]==='requirements'"),'共享需求接口缺失');
expect(schema.includes('collab_requirement_workspaces')&&schema.includes('collab_requirements'),'共享需求表缺失');
expect(worker.includes("path[0]==='state'"),'共享浏览器历史接口缺失');
expect(schema.includes('collab_browser_state'),'共享浏览器历史表缺失');
expect(html.includes('a3CloudStateBootstrap'),'页面未在登录后恢复跨设备历史');
expect(html.includes("'a3_local_key'"),'跨设备同步未排除本机 API Key');

console.log('preview regression: PASS');
