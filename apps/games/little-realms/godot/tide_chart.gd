extends RefCounted
# Keys are stable across reordered communities, translated labels and new routes.
const PEOPLE={
 "tide_guides":{"name":"Người Dẫn Triều","port":"drift_harbor","pilot":"mien","display":"Miên","color":"29bda9"},
 "light_weavers":{"name":"Người Dệt Quang","port":"leaf_post","pilot":"tam","display":"Tầm","color":"ffb653"}
}
const HOME="tide_guides"
const PORT="drift_harbor"
const PILOT="mien"
const DISH="porcelain"
const LAKE="lotus_pool"
const LEAF="broken_leaf"
const REACH=16.
const WAIT=96.
const FALL=6.
const CLOCKS={"leaf_post":240.,"drift_harbor":60.}
const COURSES={
 "porcelain":{"name":"Đĩa Nguyệt","gates":[46.,78.,111.],"stops":["Vòm men lam","Phao trăng","Đĩa Nguyệt"],"signs":[[2,1,3],[1,3,2,1],[3,2,1,2,3]]},
 "lotus_pool":{"name":"Hồ Súng","gates":[54.,99.,148.],"stops":["Cửa sậy","Phao sao","Hồ Súng"],"signs":[[1,3,2],[3,2,1,3],[2,1,3,1,2]]}
}

static func date(seconds,place):
 var cycle=CLOCKS[place]
 var hours=6.+24.*seconds/cycle
 var mins=floori(fposmod(hours,24.)*60.)
 return "N%d  %02d:%02d"%[1+floori(hours/24.),floori(mins/60.),mins%60]

static func point(d,site):
 var u=clampf((d-22.)/(COURSES[site].gates[2]-22.),0.,1.)
 var t=smoothstep(0.,1.,u)
 var sign_x=-1. if site==DISH else 1.
 var side=sign_x*(t*27.+sin(u*TAU*1.5)*sin(u*PI)*7.5)
 return Vector3(side,.32,-d)

static func pearl(i,site):
 var d=lerpf(22.,COURSES[site].gates[2]-3.,[.08,.18,.37,.48,.73,.89][i])
 return point(d,site)+Vector3(1.93 if i%3==1 or i==3 else -1.93,.61,0.)

static func port_at(site,flight):
 var fall=clampf(flight/1.55,0.,1.)
 var drift=smoothstep(1.55,FALL,flight)
 var p=point(lerpf(22.,COURSES[site].gates[2]+5.1,drift),site)
 p.y+=3.52*(1.-fall*fall)+.72*sin(PI*drift)
 return p

static func berth(g):
 if g.stage<2:return LEAF
 if g.stage==2:return "current" if g.flight>0. else LEAF
 return g.site
