import os,sys,json,uuid,subprocess,struct
from pathlib import Path
try:
 _logdir=Path.home()/'Library/Application Support/DownerQt';_logdir.mkdir(parents=True,exist_ok=True)
 _log=open(_logdir/'launch.log','a',buffering=1);sys.stderr=_log
except Exception:pass
from urllib.parse import urlsplit
os.environ['QT_QUICK_CONTROLS_STYLE']='Basic'
os.environ['QT_WEBVIEW_PLUGIN']='native'
os.umask(0o077)
from PySide6.QtCore import QObject,Signal,Property,Slot,QUrl,QProcess,QTimer,QProcessEnvironment
from PySide6.QtWidgets import QApplication,QFileDialog
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtWebView import QtWebView
from PySide6.QtGui import QDesktopServices,QIcon,QImage
from PySide6.QtQuick import QQuickImageProvider
root=Path(__file__).resolve().parent
store=Path.home()/'Library/Application Support/DownerQt/state.json'
# 自包含包布局：Downer.app/Contents/Resources/{runtime,bin,lib,site-packages,engine-site-packages}
# 从源码目录运行时，使用同目录 Downer.app 包内组件；不再依赖 Homebrew 或外部目录。
resources=root if (root/'runtime').is_dir() else root/'Downer.app/Contents/Resources'
bin_dir=resources/'bin'
lib_dir=resources/'lib'
engine_python=resources/'runtime/python3.14/bin/python3.14'
engine_site=resources/'engine-site-packages'
deno_path=bin_dir/'deno'
# PO Token provider（bgutil 2.0.2，script 模式 + 包内 deno）：本地生成令牌，不用登录态。
pot_server=resources/'pot-provider/server'
os.environ['PATH']=str(bin_dir)+':/usr/bin:/bin:/usr/sbin:/sbin'
def engine_env():
 env=QProcessEnvironment.systemEnvironment()
 env.insert('PATH',str(bin_dir)+':/usr/bin:/bin:/usr/sbin:/sbin')
 env.insert('PYTHONHOME',str(resources/'runtime/python3.14'))
 env.insert('PYTHONPATH',str(engine_site))
 env.insert('PYTHONNOUSERSITE','1')
 env.insert('DYLD_FALLBACK_LIBRARY_PATH',str(lib_dir))
 cacert=engine_site/'certifi/cacert.pem'
 if cacert.exists():env.insert('SSL_CERT_FILE',str(cacert))
 return env
# YouTube 客户端轮换：首选 mweb/tv/web_safari（配合 PO Token，mweb 的 GVS 请求会带令牌）；
# 被 bot-check 时依次换嵌入/VR/TV 等客户端重试。不使用任何登录态 Cookie。
YT_CLIENT_ATTEMPTS=['android_vr,web_embedded','web_safari,mweb,tv','tv_downgraded,android_vr,web_embedded']
def is_youtube(url):
 return (urlsplit(url).hostname or '').removeprefix('www.') in ('youtube.com','youtu.be','music.youtube.com','m.youtube.com')
# curl_cffi 浏览器 TLS 指纹模拟（yt-dlp 官方可选依赖，pin 版 curl-cffi 0.17.0）：
# Bilibili 412 / Vimeo / Rumble 403 都是 TLS 指纹类拦截，对这些站点启用 --impersonate chrome；
# YouTube 走 PO Token 路径，不加 impersonate，避免影响已验证的客户端组合。
IMPERSONATE_HOSTS=('bilibili.com','vimeo.com','rumble.com')
def needs_impersonate(url):
 host=(urlsplit(url).hostname or '').lower()
 return any(host==h or host.endswith('.'+h) for h in IMPERSONATE_HOSTS)
# 登录 Cookie（用户 2026-12-18 批准）：Bilibili 412 风控与 Vimeo 登录限制靠 TLS 指纹过不去，
# 只对这两个域名用 yt-dlp 的 --cookies-from-browser 在本机直接读取浏览器登录态，
# 仅使用内置浏览器登录态；Cookie 不带离本机，其他站点不带 Cookie。
COOKIE_HOSTS=('bilibili.com','vimeo.com')
# 内置浏览器（QtWebView native/WKWebView）为第一来源：其登录态由系统持久化在
# ~/Library/Cookies/<bundle id>.binarycookies，应用自己可读；解析后只保留
# bilibili/vimeo 域名，写 Netscape 格式到应用数据目录（0600）供 yt-dlp --cookies 使用。
# 不打印、不上报任何 Cookie 值。
COOKIE_SOURCES=('builtin',)  # 用户决定：仅内置浏览器，不再查 Chrome/Safari/Firefox
COOKIE_SOURCE_NAMES={'builtin':'内置浏览器','chrome':'Chrome','safari':'Safari','firefox':'Firefox'}
builtin_cookies_file=store.parent/'builtin-cookies.txt'
def _binarycookies(data):
 # 解析 macOS BinaryCookies 格式，返回 (domain,path,secure,expiry,name,value) 列表。
 if data[:4]!=b'cook':return []
 num_pages=struct.unpack('>i',data[4:8])[0]
 sizes=struct.unpack('>'+'i'*num_pages,data[8:8+4*num_pages])
 out=[];off=8+4*num_pages
 for size in sizes:
  page=data[off:off+size];off+=size
  if len(page)<8:continue
  count=struct.unpack('<i',page[4:8])[0]
  offsets=struct.unpack('<'+'i'*count,page[8:8+4*count])
  for co in offsets:
   try:
    flags=struct.unpack('<i',page[co+8:co+12])[0]
    uo,no,po,vo=struct.unpack('<4i',page[co+16:co+32])
    expiry=struct.unpack('<d',page[co+40:co+48])[0]
    def txt(o):
     end=page.index(b'\0',co+o);return page[co+o:end].decode(errors='replace')
    domain,name,path,value=txt(uo),txt(no),txt(po),txt(vo)
   except Exception:continue
   out.append((domain,path or '/',bool(flags&1),int(expiry+978307200) if expiry>0 else 0,name,value))
 return out
def _wk_cookies():
 # 通过 WKHTTPCookieStore 读取内置浏览器（WKWebView 默认数据存储）的 Cookie。
 # 文件路径受 TCC 保护读不到，原生 API 是正道。只返回 bilibili/vimeo 域名行，不打印值。
 import ctypes,ctypes.util,time as _time
 objc=ctypes.CDLL('/usr/lib/libobjc.A.dylib')
 ctypes.CDLL('/System/Library/Frameworks/WebKit.framework/WebKit')
 objc.objc_getClass.restype=ctypes.c_void_p;objc.objc_getClass.argtypes=[ctypes.c_char_p]
 objc.sel_registerName.restype=ctypes.c_void_p;objc.sel_registerName.argtypes=[ctypes.c_char_p]
 send=objc.objc_msgSend
 def msg(obj,sel,restype=ctypes.c_void_p,argtypes=(),*args):
  send.restype=restype;send.argtypes=[ctypes.c_void_p,ctypes.c_void_p]+list(argtypes)
  return send(obj,objc.sel_registerName(sel.encode()),*args)
 def nsstr(obj):
  if not obj:return ''
  c=msg(obj,'UTF8String',ctypes.c_char_p)
  return c.decode(errors='replace') if c else ''
 store=msg(msg(objc.objc_getClass(b'WKWebsiteDataStore'),'defaultDataStore'),'httpCookieStore')
 result={}
 INVOKE=ctypes.CFUNCTYPE(None,ctypes.c_void_p,ctypes.c_void_p)
 def _cb(block,cookies):
  rows=[]
  try:
   count=msg(cookies,'count',ctypes.c_ulong)
   for i in range(count):
    ck=msg(cookies,'objectAtIndex:',ctypes.c_void_p,[ctypes.c_ulong],i)
    domain=nsstr(msg(ck,'domain'));host=domain.lstrip('.').lower()
    if not any(host==h or host.endswith('.'+h) for h in COOKIE_HOSTS):continue
    exp_obj=msg(ck,'expiresDate')
    expiry=int(msg(exp_obj,'timeIntervalSince1970',ctypes.c_double)) if exp_obj else 0
    rows.append((domain,nsstr(msg(ck,'path')) or '/',bool(msg(ck,'isSecure',ctypes.c_bool)),expiry,nsstr(msg(ck,'name')),nsstr(msg(ck,'value'))))
  except Exception as e:
   print(f'wk cookies error: {e!r}',file=sys.stderr,flush=True)
  result['rows']=rows
 invoke=INVOKE(_cb)
 libsys=ctypes.CDLL('/usr/lib/libSystem.B.dylib')
 class Descriptor(ctypes.Structure):
  _fields_=[('reserved',ctypes.c_ulong),('size',ctypes.c_ulong)]
 class Block(ctypes.Structure):
  _fields_=[('isa',ctypes.c_void_p),('flags',ctypes.c_int),('reserved',ctypes.c_int),('invoke',ctypes.c_void_p),('descriptor',ctypes.POINTER(Descriptor))]
 desc=Descriptor(0,ctypes.sizeof(Block))
 isa=ctypes.addressof(ctypes.c_char.in_dll(libsys,'_NSConcreteStackBlock'))
 block=Block(isa,0,0,ctypes.cast(invoke,ctypes.c_void_p).value,ctypes.pointer(desc))
 msg(store,'getAllCookies:',None,[ctypes.c_void_p],ctypes.byref(block))
 # completion 在主队列回调，泵送事件循环等待（最多 3 秒）
 from PySide6.QtCore import QCoreApplication
 deadline=_time.time()+3
 while 'rows' not in result and _time.time()<deadline:
  QCoreApplication.processEvents()
  _time.sleep(0.02)
 return result.get('rows',[])
def refresh_builtin_cookies():
 # 每次下载前重新解析内置浏览器 Cookie，保证刚登录的登录态立即生效；返回可用条数。
 try:rows=_wk_cookies()
 except Exception as e:
  print(f'wk cookies failed: {e!r}',file=sys.stderr,flush=True);rows=[]
 if rows:
  print(f'wk cookies matched: {len(rows)}',file=sys.stderr,flush=True)
 else:
  rows=_file_cookies()
 lines=['# Netscape HTTP Cookie File']
 for domain,path,secure,expiry,name,value in rows:
  host=domain.lstrip('.').lower()
  if not any(host==h or host.endswith('.'+h) for h in COOKIE_HOSTS):continue
  if not name or '\t' in name or '\t' in value:continue
  lines.append('\t'.join([domain,'TRUE' if domain.startswith('.') else 'FALSE',path,'TRUE' if secure else 'FALSE',str(expiry),name,value]))
 try:
  builtin_cookies_file.parent.mkdir(parents=True,exist_ok=True)
  fd=os.open(builtin_cookies_file,os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600)
  with os.fdopen(fd,'w') as f:f.write('\n'.join(lines)+'\n')
  os.chmod(builtin_cookies_file,0o600)
 except Exception:return 0
 print(f'builtin cookies: {len(lines)-1}',file=sys.stderr,flush=True)
 return len(lines)-1
def _file_cookies():
 candidates=[Path.home()/'Library/Cookies/cn.yohal.DownerQt.binarycookies',
  Path.home()/'Library/Cookies/org.python.python.binarycookies',
  Path.home()/'Library/Containers/cn.yohal.DownerQt/Data/Library/Cookies/Cookies.binarycookies']
 try:
  for pat in ('*Downer*','*python*','*Python*','cn.yohal*','org.python*'):
   candidates+=sorted((Path.home()/'Library/Cookies').glob(pat+'.binarycookies'))
 except Exception:pass
 rows=[];best=None
 for src in dict.fromkeys(candidates):
  try:parsed=_binarycookies(src.read_bytes())
  except Exception:continue
  matched=sum(1 for d,*_ in parsed if any(d.lstrip('.').lower()==h or d.lstrip('.').lower().endswith('.'+h) for h in COOKIE_HOSTS))
  print(f'builtin cookie source {src.name}: total={len(parsed)} matched={matched}',file=sys.stderr,flush=True)
  if matched and (best is None or matched>best[0]):best=(matched,parsed)
 if best:rows=best[1]
 return rows
def needs_cookies(url):
 host=(urlsplit(url).hostname or '').lower()
 return any(host==h or host.endswith('.'+h) for h in COOKIE_HOSTS)
def cookie_site_name(url):
 return 'Bilibili' if 'bilibili' in (urlsplit(url).hostname or '') else 'Vimeo'
def is_cookie_error(text):
 t=(text or '').lower()
 return any(k in t for k in ('cookie','412','precondition failed','log in','login','sign in','403','forbidden','could not copy','keychain','unable to extract'))
def is_bot_error(text):
 t=(text or '').lower()
 return any(k in t for k in ('not a bot','sign in to confirm','要求登录验证','po token','http error 403','403: forbidden'))
def error_text(line):
 if "confirm you" in line.lower() and "not a bot" in line.lower():
  return "YouTube 对当前客户端做了机器人验证，换客户端重试后仍失败。请稍后再试。"
 return line
def download_url(url,playlist):
 u=urlsplit(url)
 if u.hostname in ('youtu.be','www.youtu.be') and not playlist:
  key=u.path.strip('/')
  if len(key)==11 and all(c.isalnum() or c in '_-' for c in key):
   return 'https://youtu.be/'+key
 # Bilibili 英文站链接 /en/video/BV... 不被提取器匹配，会走 generic 下载网页再后处理失败；
 # 规范化为标准 /video/BV... 并去掉分享跟踪参数。
 if (u.hostname or '').endswith('bilibili.com'):
  path=u.path
  if path.startswith('/en/'):path=path[3:]
  return f'https://www.bilibili.com{path}'
 return url
class Backend(QObject):
 changed=Signal()
 progress=Signal()
 def __init__(self):
  super().__init__()
  self.opts=dict(type='音频',audio='M4A',video='MP4',rate='128kbps',height='最佳',smart=True,playlist=False,sub='关闭',speed='不限',folder=str(Path.home()/'Movies/Downer'))
  data=json.loads(store.read_text()) if store.exists() else {}
  self.opts.update(data.get('prefs',{}))
  self.items=data.get('jobs',[])
  for j in self.items:
   if j['name'].startswith("o suppress this warning"):j['name']=urlsplit(j['url']).hostname
   if j['state']=='失败':j['info']=error_text(j['info'])
   if j['state'] in ('下载中','等待中'):j.update(state='已暂停',info='')
  self.err=''; self.active=None; self.attempt=0; self.cookie_idx=0; self.p=QProcess(self)
  self.p.setProcessChannelMode(QProcess.MergedChannels)
  self.p.readyReadStandardOutput.connect(self.read)
  self.p.finished.connect(self.finished)
  self.p.errorOccurred.connect(self.failed)
 @Property('QVariantMap',notify=changed)
 def options(self):return self.opts
 @Property('QVariantList',notify=progress)
 def jobs(self):return self.items[::-1]
 @Property(str,notify=changed)
 def error(self):return self.err
 def save(self):
  store.parent.mkdir(exist_ok=True,parents=True)
  tmp=store.with_suffix('.tmp')
  tmp.write_text(json.dumps(dict(prefs=self.opts,jobs=self.items),ensure_ascii=False))
  tmp.replace(store)
  self.progress.emit()
 @Slot(str,'QVariant')
 def setOption(self,k,v):
  if k in self.opts:self.opts[k]=v;self.changed.emit();self.save()
 @Slot()
 def choose(self):
  path=QFileDialog.getExistingDirectory(None,'保存到',self.opts['folder'])
  if path:self.setOption('folder',path)
 @Slot()
 def openFolder(self):
  d=Path(self.opts['folder']);d.mkdir(exist_ok=True,parents=True);QDesktopServices.openUrl(QUrl.fromLocalFile(str(d)))
 @Slot(result=str)
 def clipboard(self):return QApplication.clipboard().text().strip()
 @Slot(str,result=bool)
 def add(self,s):
  links=s.split()
  try:
   for l in links:
    u=urlsplit(l)
    if u.scheme not in ['http','https'] or not u.hostname or u.username or u.password:raise ValueError()
   if not links:raise ValueError()
  except ValueError:
   self.err='请输入有效的 HTTP 或 HTTPS 链接';self.changed.emit();return False
  self.err='';self.changed.emit()
  o=self.opts.copy()
  for l in links:
   self.items.append(dict(id=uuid.uuid4().hex,url=l,name=urlsplit(l).hostname,state='等待中',mode=o['audio' if o['type']=='音频' else 'video'],info='',opts=o,file=''))
  self.save(); self.run();return True
 def run(self,attempt=0,job=None,cookie_idx=0):
  if self.active:return
  j=job or next((x for x in self.items if x['state']=='等待中'),None)
  if not j:return
  o=j['opts']
  # 不用 --check-formats：它会逐个探测格式 URL，容易触发 PO Token/403 误判且拖慢解析。
  args=['--ignore-config','--retries','4','--fragment-retries','4','--retry-sleep','http:exp=1:8','--yes-playlist' if o['playlist'] else '--no-playlist','--continue','--no-overwrites','--newline','--no-color','--progress','--progress-template','download:DOWNER_PROGRESS:%(progress._percent_str)s  %(progress._speed_str)s','--print','before_dl:DOWNER_TITLE:%(title)s','--print','after_move:DOWNER_FILE:%(filepath)s','--no-simulate','-P',o['folder'],'-o','%(title).160B [%(id)s].%(ext)s']
  if deno_path.exists():args+=['--js-runtimes',f'deno:{deno_path}']
  if bin_dir.exists():args+=['--ffmpeg-location',str(bin_dir)]
  if needs_impersonate(j['url']) and (engine_site/'curl_cffi').is_dir():args+=['--impersonate','chrome']
  if needs_cookies(j['url']):
   source=COOKIE_SOURCES[min(cookie_idx,len(COOKIE_SOURCES)-1)]
   if source=='builtin':
    if refresh_builtin_cookies()>0:args+=['--cookies',str(builtin_cookies_file)]
   else:args+=['--cookies-from-browser',source]
  clients=YT_CLIENT_ATTEMPTS[attempt] if attempt<len(YT_CLIENT_ATTEMPTS) else None
  # fetch_pot=always：默认 auto 时 player 请求不带 PO Token，会被 bot-check 且 provider 不会被调用。
  if clients and is_youtube(j['url']):args+=['--extractor-args',f'youtube:player_client={clients};fetch_pot=always']
  if is_youtube(j['url']) and (pot_server/'src/generate_once.ts').exists():
   args+=['--extractor-args',f'youtubepot-bgutilscript:server_home={pot_server}']
  if o['speed']!='不限':args+=['--limit-rate',o['speed']]
  if o['type']=='音频':
   args+=['-x','--audio-format',o['audio'].lower(),'-f','ba[ext=m4a]/ba/b' if o['audio']=='M4A' else 'ba/b','--audio-quality',o['rate'][:-4]+'K']
  else:
   if o['height']!='最佳':
    # 末尾 /b 兜底：竖屏等格式高度超限时（如 TikTok 720x1280）也能下到可用格式。
    h=o['height'][:-1];args+=['-f',f'bv*[height<={h}]+ba/b[height<={h}]/b[height<=?{h}]/b']
   if o['video']!='自动':args+=['--merge-output-format',o['video'].lower(),'--remux-video',o['video'].lower()]
   if o['sub']!='关闭':args+=['--write-subs','--sub-langs',{'中文':'zh.*','英文':'en.*','中英双语':'zh.*,en.*'}[o['sub']],'--convert-subs','srt']
  self.active=j;self.stopping=False;self.last='';self.attempt=attempt;self.cookie_idx=cookie_idx
  if needs_cookies(j['url']):
   browser_name=COOKIE_SOURCE_NAMES[COOKIE_SOURCES[min(cookie_idx,len(COOKIE_SOURCES)-1)]]
   j.update(state='下载中',info=f'正在使用{browser_name}登录态解析…')
  else:
   j.update(state='下载中',info='正在解析…' if attempt==0 else f'正在换客户端重试（{attempt}/{len(YT_CLIENT_ATTEMPTS)-1}）…')
  self.save()
  # 只用包内引擎：包内 Python 3.14 + engine-site-packages 里的 yt-dlp。
  self.p.setProcessEnvironment(engine_env())
  self.p.start(str(engine_python),['-s','-m','yt_dlp']+args+['--',download_url(j['url'],o['playlist'])])
 def read(self):
  j=self.active
  while j and self.p.canReadLine():
   line=bytes(self.p.readLine()).decode(errors='replace').strip()
   if line.startswith('DOWNER_FILE:/'):j['file']=line.removeprefix('DOWNER_FILE:');j['name']=Path(j['file']).name
   elif line.startswith('DOWNER_TITLE:'):j['name']=line.removeprefix('DOWNER_TITLE:')
   elif line.startswith('DOWNER_PROGRESS:'):j['info']=line.removeprefix('DOWNER_PROGRESS:')
   elif 'PO Token' in line or '[pot' in line:print(line,file=sys.stderr,flush=True)
   elif line.startswith('ERROR:'):print(line,file=sys.stderr,flush=True);self.last=error_text(line)
   elif not self.last:self.last=error_text(line)
  self.progress.emit()
 def failed(self,err):
  if err==QProcess.FailedToStart:self.last='无法启动 yt-dlp';self.finished(1)
 def finished(self,code,*_):
  j=self.active
  if not j:return
  self.read()
  if self.stopping:j.update(state='已暂停',info='')
  elif code==0 and Path(j['file']).is_file():j.update(state='已完成',info=j['file'])
  elif is_youtube(j['url']) and is_bot_error(self.last) and self.attempt+1<len(YT_CLIENT_ATTEMPTS):
   # 默认客户端被 YouTube bot-check 时自动换客户端重试，不需要登录态。
   attempt=self.attempt+1;self.active=None;j.update(state='等待中',info='');self.save()
   delay=(8,20)[min(attempt-1,1)];j.update(info=f'验证拦截，{delay} 秒后换客户端重试…');self.save();QTimer.singleShot(delay*1000,lambda:self.run(attempt,j));return
  elif needs_cookies(j['url']) and is_cookie_error(self.last) and self.cookie_idx+1<len(COOKIE_SOURCES):
   # 当前浏览器的登录态过不去（未装/未登录/被风控）时，依次换下一个浏览器重试。
   cookie_idx=self.cookie_idx+1;self.active=None
   browser_name=COOKIE_SOURCE_NAMES[COOKIE_SOURCES[cookie_idx]]
   j.update(state='等待中',info=f'登录态未通过，正在改用{browser_name}重试…');self.save()
   QTimer.singleShot(3000,lambda:self.run(0,j,cookie_idx));return
  elif needs_cookies(j['url']) and is_cookie_error(self.last):
   j.update(state='失败',info=f"{cookie_site_name(j['url'])} 需要登录态：请先在应用内置浏览器内打开 {cookie_site_name(j['url'])} 并登录，再重新下载（Cookie 过期需重新登录）。")
  else:j.update(state='失败',info=self.last or '未生成文件')
  self.active=None;self.save();QTimer.singleShot(0,self.run)
 @Slot(str,str)
 def action(self,key,action):
  if action=='clear':self.items=[x for x in self.items if x['state']!='已完成'];self.save();return
  j=next((x for x in self.items if x['id']==key),None)
  if not j:return
  if action=='remove' and j!=self.active:self.items.remove(j)
  elif action=='show':subprocess.Popen(['/usr/bin/open','-R',j['file']])
  elif j==self.active:self.stopping=True;self.p.terminate()
  elif j['state']=='已完成':QDesktopServices.openUrl(QUrl.fromLocalFile(j['file']))
  elif j['state']=='等待中':j.update(state='已暂停')
  else:j.update(state='等待中');self.run()
  self.save()
 def stop(self):
  if self.active:self.stopping=True;self.p.terminate();self.p.waitForFinished(2000)
class BrandIconProvider(QQuickImageProvider):
 # Use the same bundled macOS icon for in-app illustrations, without setting the Dock icon.
 def __init__(self):
  super().__init__(QQuickImageProvider.Image)
  icon=root/'icon.icns'
  if not icon.exists():icon=root/'assets/downer-app-icon.icns'
  self.image=QIcon(str(icon)).pixmap(1024,1024).toImage()
  if self.image.isNull():raise RuntimeError('Downer app icon could not be loaded')
 def requestImage(self,id,size,requestedSize):
  if id!='downer':return QImage()
  if size is not None:
   size.setWidth(self.image.width());size.setHeight(self.image.height())
  return self.image
if __name__=='__main__':
 QtWebView.initialize()
 app=QApplication(['Downer'])
 app.setApplicationName('Downer')
 app.setApplicationVersion("3.2.0")
 backend=Backend()
 engine=QQmlApplicationEngine()
 engine.addImageProvider("brand",BrandIconProvider())
 engine.rootContext().setContextProperty('api',backend)
 engine.load(QUrl.fromLocalFile(str(root/'ui/Main.qml')))
 if not engine.rootObjects():sys.exit(1)
 app.aboutToQuit.connect(backend.stop)
 rc=app.exec()
 import shiboken6
 shiboken6.delete(engine)
 sys.exit(rc)
