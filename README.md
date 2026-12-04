# ARTEX 澧炲己鐗?路 閮ㄧ讲涓庝娇鐢?
> 鍩轰簬 Hinln/ARTEX 鐨?L4-L8 鏀诲嚮寮哄寲鐗堬紙WAF 缁曡繃鐭╅樀 / 涓夋。娲惧崟 / 6 Workers / 鐭ヨ瘑搴撴敞鍏?/ 鍐呭瓨椹?sidecar锛?
## 涓€銆佷竴閿儴缃诧紙鍏ㄦ柊 Ubuntu/Debian 鏈嶅姟鍣紝root 涓嬩竴鏉″懡浠わ級

```bash
curl -fsSL https://raw.githubusercontent.com/yingzi-max/artex-enhanced/main/install.sh | bash
```

鎴栨墜鍔細

```bash
git clone https://github.com/yingzi-max/artex-enhanced
cd <REPO> && bash install.sh
```

**瀹屾垚鍚庤嚜鍔ㄨ緭鍑猴細**

```
 缃戠珯 : http://<鏈嶅姟鍣↖P>:8787
 璐﹀彿 : ARTEX
 瀵嗙爜 : <闅忔満鐢熸垚锛屽彧鏄剧ず涓€娆?
```

鍑瘉鍚屾椂淇濆瓨鍦ㄦ湇鍔″櫒 `/opt/artex2/credentials.txt`銆?蹇樿瀵嗙爜锛歚journalctl -u artex` 鐪嬩笉鍒扮殑璇濓紝鏈嶅姟鍣ㄤ笂鎵ц
`curl -X POST http://127.0.0.1:8787/api/auth/change-password`锛堥渶鏃у瘑鐮侊級锛?鎴栧垹 `/opt/artex2/data` 閲嶅惎瀹瑰櫒閲嶆柊鍒濆鍖栵紙浼氭竻绌烘暟鎹級銆?
## 浜屻€侀娆′娇鐢紙5 鍒嗛挓涓婃墜锛?
1. **閰嶆ā鍨嬫笭閬?*锛氱櫥褰?鈫?宸︿晶銆岀郴缁?鈫?LLM銆嶁啋 鍙充笂銆屾柊寤恒€?   - 鍚嶇О闅忔剰锛堝 mhenwa锛?   - 鏍煎紡閫?**OpenAI (Chat Completions)**
   - 妯″瀷濉?`deepseek-v4.1-flash`锛堟垨鐢ㄤ綘鑷繁鐨勬ā鍨嬪悕锛?   - Base URL 濉?`https://api.mhenwa.cc/v1`锛堟垨浣犵殑娓犻亾锛?   - API Key 濉綘鐨?key 鈫?淇濆瓨 鈫?鍗＄墖涓娿€岃涓烘縺娲汇€?2. **寮€鎵?*锛氬乏渚с€屽姛鑳?鈫?浠诲姟銆嶁啋 鍙充笂銆屾柊寤轰换鍔°€?   - 鎻忚堪锛氭祴璇曞璞★紙鎺堟潈鐩爣 URL锛?   - 鐩爣锛氳杈炬垚浠€涔堬紙濡傘€屽畬鎴愪睛瀵熲啋婕忔礊楠岃瘉鈫掑甫璇佹嵁鎶ュ憡銆嶏級
   - 鍒涘缓鍚?*鍏ㄨ嚜鍔?*锛歱lanner 鑷姩瑙勫垝 鈫?6 涓?Worker 骞跺彂鎵ц 鈫?婕忔礊鑷姩涓婃姤 鈫?鎶ュ憡鑷姩鐢熸垚
3. **鐪嬬粨鏋?*锛氬乏渚с€屽彂鐜般€嶇湅婕忔礊鍒楄〃锛堜弗閲嶅害/璇佹嵁/澶嶆祴鎸夐挳锛夛紱浠诲姟椤电湅杩涘害涓?Token 娑堣€?
## 涓夈€佸寮虹増鐗规湁鍔熻兘

| 鍔熻兘 | 鍦ㄥ摢鐢?|
|---|---|
| **WAF 鑷姩璇嗗埆+缁曡繃** | 鍏ㄨ嚜鍔細琚嫤鏃惰嚜鍔ㄥ垽鍘傚晢锛圕F/Akamai/闃块噷/鑵捐/瀹夊叏鐙?360鈥︼級骞舵妸缁曡繃鐭╅樀鍥炵亴涓嬩竴杞紙TLS 鎸囩汗/鍙岀紪鐮?鍒嗗潡/鍙傛暟姹℃煋鈥︼級 |
| **涓夋。鎴樻湳娲惧崟** | 鍏ㄨ嚜鍔細妗?鎵撶┛锛堟湁婕忔礊鐩存帹褰卞搷闈級鈫?妗?鎵撻€氾紙纭鍙枒闈級鈫?妗?鎵撻潰锛堜睛瀵燂級锛涙繁搴︿紭鍏堜簬瑕嗙洊搴?|
| **鎸囨尌鎬濊矾锛圖octrine锛?* | 绯荤粺 鈫?绯荤粺閰嶇疆 鍙€夛細rce-first / attack-web / recon / post-exploit |
| **鐭ヨ瘑搴?* | 鍐呯疆锛氭鍣?40803 鏉?/ Payload 6693 / Nuclei 11096 / MSF 5057锛宲lanner 鑷姩璺敱 |
| **鎷︽埅鎬佸娍** | 浠诲姟璇︽儏 graph 閲岀湅 waf 瀛楁锛坆locked_total/hard_banned锛?|
| **鍐呭瓨椹?sidecar** | 鏈嶅姟鍣ㄤ笂 `scripts/sidecar.sh up` 璧?Java Chains(:8011) + MemShellParty(:18080)锛寃orker 鐢?Bash 璋?|

## 鍥涖€佽繍缁村懡浠?
```bash
systemctl status artex        # 鐘舵€?journalctl -u artex -f        # 瀹炴椂鏃ュ織
systemctl restart artex       # 閲嶅惎
cat /opt/artex2/credentials.txt   # 鐪嬪嚟璇?```

## 浜斻€佹敞鎰?
- 鏈伐鍏蜂负鏀诲嚮鎬у畨鍏ㄨ瘎浼板钩鍙帮紝**浠呯敤浜庢巿鏉冩祴璇?*锛堣嚜鏈夎祫浜?涔﹂潰鎺堟潈/鍏紑闈跺満锛夈€?- 澶у簱锛圕VE脳CPE 309 涓囨潯锛夊彲閫夛細鎶?kb/big 鏀惧埌鏈嶅姟鍣?`/opt/artex2/assets/kb/big` 鍚庨噸鍚€?- 鎹㈡湇鍔″櫒 = 鏂版湇鍔″櫒璺戜竴閬嶃€屼竴閿儴缃层€嶅嵆鍙紝鏁版嵁涓嶈縼绉汇€?