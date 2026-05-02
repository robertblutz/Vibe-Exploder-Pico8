pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
start_x=56
start_y=20
enemy_spawn_count=3
enemy_spawn_spacing=24
side_swoop_start_x=64
side_swoop_top_y=-8
side_swoop_mid_y=60
side_swoop_overshoot=20
side_swoop_period=3.5
side_enemy_hp=10

move_lr_speed=0.0875
move_lr_amp=40
bob_speed=0.8
bob_amp=2
player_speed=1
player_min_x=4
player_max_x=116
player_min_y=0
player_max_y=120

fan_bullets=12
fan_spread=120
fan_speed=0.5
a_alt_deg=5
fan_fire_delay_s=0.33
burst_fire_delay_s=0.25
aim_fire_delay_s=0.2
rot_fire_delay_s=0.05

burst_bullets=10
burst_spread=90
burst_speed=1
aim_bullets=4
aim_speed=1
aim_spread_angle=15
aim_jitter_deg=2
rotate_speed_deg=25
rot_step_deg=20
str_bullets=10
str_max_speed=1.5
str_min_speed=0.5
str_fire_delay_s=0.75
str_spread_count=3
str_spread_angle=5
seeker_delay=25
seeker_dur=30
max_seekers=10
seeker_n=5
seeker_speed=1.5
seeker_speed_initial=0.4
seeker_spread=45
seeker_fire_delay_s=2.0
seeker_turn_rate=0.008
wave_min_deg=180
wave_max_deg=360
player_fan_bullets=3
player_fan_spread=10
player_fan_speed=1.75
player_fan_spawn_x=4
player_fan_spawn_y=0
player_bullet_outer_color=1
player_bullet_inner_color=12

bullet_spawn_x=8
bullet_spawn_y=8
bullet_cull_pad=3
max_bullets=500
bullet_outer_radius=1
bullet_inner_radius=0
bullet_outer_color=9
bullet_inner_color=10
hit_fx_color=9
hit_fx_max_r=3
hit_fx_grow=0.5
player_hit_fx_grow=0.25
hit_flash_frames=6
side_death_fx_color=9
side_death_fx_max_r=8
side_death_fx_grow=0.45
side_death_spark_color=14
side_death_spark_count=4
side_death_spark_max_r=3
side_death_spark_grow=0.2
side_death_spark_jitter=4
spark_shard_color=7
spark_shard_life=45
spark_shard_life_var=20
spark_shard_speed=0.25
spark_shards_per_spark=4

tank_speed=14.4
tank_body_hp=20
tank_turret_hp=10
tank_fire_delay_s=1.0
tank_burst_n=3
tank_burst_gap_s=0.1
tank_bullet_speed=1.5
tank_respawn_delay_s=2.0
tank_min_sep=32

show_perf=true

mode_labels={"fan","burst","aim","rot","wave","str","seek"}
mode_keys={"fan","burst","aim","rot","wave","straight","seek"}
t=0
bullets={}
hit_fx={}
spark_shards={}

entity_defs={}
entities={}
player_e=nil
enemy_entities={}
movement_behaviors={}
fire_behaviors={}
draw_behaviors={}
side_slots={}
side_respawn_cd=0
tank_slots={}
mode_fire={}
side_death_fx={
 color=side_death_fx_color,max_r=side_death_fx_max_r,grow=side_death_fx_grow,
 spark_color=side_death_spark_color,spark_count=side_death_spark_count,
 spark_max_r=side_death_spark_max_r,spark_grow=side_death_spark_grow,
 spark_jitter=side_death_spark_jitter,shards=spark_shards_per_spark
}
side_fire_cfg={
 type="enemy_fire_forward",
 params={
  spawn_x=16,spawn_y=16,spawn_cx=16,spawn_cy=8,
  speed=aim_speed*1.25,delay=6/60
 }
}
side_move_cfg={
 type="enemy_swoop_cycle",
 params={
  start_x=side_swoop_start_x,top_y=side_swoop_top_y,
  mid_y=side_swoop_mid_y,overshoot=side_swoop_overshoot,
  period=side_swoop_period
 }
}

function build_entity_defs()
 entity_defs={
  player={
   kind="player",
   hp_max=10,
   parts={
    {spr=16,dx=-6,dy=0},
    {spr=16,dx=6,dy=0,fx=true},
    {spr=17,dx=0,dy=0}
   },
   hitboxes={{x=3,y=1,w=2,h=2}},
   bullet_style={oc=player_bullet_outer_color,ic=player_bullet_inner_color},
   move={
    type="player_input",
    params={
     speed=player_speed,
     min_x=player_min_x,max_x=player_max_x,
     min_y=player_min_y,max_y=player_max_y
    }
   },
   fire={
    type="player_fan_button",
    params={
     bullets=player_fan_bullets,
     spread=player_fan_spread,
     speed=player_fan_speed,
     spawn_x=player_fan_spawn_x,
     spawn_y=player_fan_spawn_y
    }
   },
   draw={type="player_draw"}
  },
  enemy={
   kind="enemy",
   hp_max=9999,
   parts={
    {spr=1,dx=0,dy=0},
    {spr=1,dx=8,dy=0,fx=true}
   },
   hitboxes={{x=0,y=0,w=16,h=8}},
   bullet_style={oc=bullet_outer_color,ic=bullet_inner_color},
   move={
    type="enemy_osc",
    params={
     start_x=start_x,start_y=start_y,
     lr_speed=move_lr_speed,lr_amp=move_lr_amp,
     bob_speed=bob_speed,bob_amp=bob_amp
    }
   },
   fire={
    type="enemy_mode_cycle",
    params={
     mode_labels=mode_labels,
     mode_default=7,
     spawn_x=bullet_spawn_x,
     spawn_y=bullet_spawn_y,
     fan={bullets=fan_bullets,spread=fan_spread,speed=fan_speed,alt_deg=a_alt_deg,delay=fan_fire_delay_s},
     burst={bullets=burst_bullets,spread=burst_spread,speed=burst_speed,delay=burst_fire_delay_s},
     aim={bullets=aim_bullets,speed=aim_speed,spread=aim_spread_angle,jitter=aim_jitter_deg,delay=aim_fire_delay_s},
     rot={step_deg=rot_step_deg,delay=rot_fire_delay_s},
     wave={min_deg=wave_min_deg,max_deg=wave_max_deg,speed_deg=rotate_speed_deg,delay=aim_fire_delay_s},
     straight={
      bullets=str_bullets,min_speed=str_min_speed,max_speed=str_max_speed,
      spread_count=str_spread_count,spread_angle=str_spread_angle,delay=str_fire_delay_s
     },
     seek={
      n=seeker_n,speed=seeker_speed,initial_speed=seeker_speed_initial,
      spread=seeker_spread,delay=seeker_fire_delay_s,max=max_seekers
     }
    }
   },
   draw={type="enemy_rot",replace=true},
   death_fx=side_death_fx
  },
  side={
   kind="enemy",
   hp_max=side_enemy_hp,
   parts={},
   hitboxes={{x=0,y=0,w=32,h=16}},
   bullet_style={oc=bullet_outer_color,ic=bullet_inner_color},
   draw={type="cross_rot",replace=true},
   death_fx=side_death_fx
  },
  tank_body={
   kind="enemy",
   hp_max=tank_body_hp,
   parts={},
   hitboxes={{x=0,y=0,w=16,h=16}},
   bullet_style={oc=bullet_outer_color,ic=bullet_inner_color},
   move={type="tank_roll",params={speed=tank_speed}},
   fire={type="none"},
   draw={type="tank_body_draw",replace=true},
   death_fx=side_death_fx
  },
  tank_turret={
   kind="enemy",
   hp_max=tank_turret_hp,
   parts={},
   hitboxes={{x=0,y=0,w=16,h=16}},
   bullet_style={oc=bullet_outer_color,ic=bullet_inner_color},
   move={type="tank_turret_follow"},
   fire={type="tank_turret_fire",params={
    burst_n=tank_burst_n,
    burst_gap=tank_burst_gap_s,
    speed=tank_bullet_speed,
    delay=tank_fire_delay_s
   }},
   draw={type="tank_turret_draw",replace=true},
   death_fx=side_death_fx
  }
 }
end

function spawn_entity(def_id,x0,y0,opts)
 local def=entity_defs[def_id]
 local hp0=def.hp_max
 if opts and opts.hp then hp0=opts.hp end
 local e={
  id=def_id,
  def=def,
  kind=def.kind,
  x=x0,y=y0,
  hp=hp0,
  alive=true,
  state={}
 }
 if opts and opts.fire then e.fire=opts.fire end
 if opts and opts.move then e.move=opts.move end
 if opts and opts.bullet_style then e.bullet_style=opts.bullet_style end
 add(entities,e)
 init_entity_state(e)
 return e
end

function get_move_cfg(e)
 return e.move or e.def.move
end

function get_fire_cfg(e)
 return e.fire or e.def.fire
end

function get_bullet_style(e)
 return e.bullet_style or e.def.bullet_style
end

function init_entity_state(e)
 local m=get_move_cfg(e)
 if m.type=="enemy_osc" then
  e.state.base_x=e.x
  e.state.base_y=e.y
 elseif m.type=="enemy_swoop_cycle" then
  local mp=m.params
  e.state.start_x=e.x
  e.state.far_x=e.x>=mp.start_x and -mp.overshoot or (128+mp.overshoot)
  e.state.top_y=mp.top_y
  e.state.mid_y=mp.mid_y
  e.state.cycle_t=0
  e.state.facing_a=0.75
  e.y=mp.top_y
 end
 local f=get_fire_cfg(e)
 if f.type=="enemy_mode_cycle" then
  local p=f.params
  e.state.mode_i=p.mode_default
  e.state.fire_cd=0
  e.state.a_alt_dir=1
  e.state.spin_a=(p.wave.min_deg+p.wave.max_deg)/720
  e.state.wave_dir=-1
 end
 e.state.hit_flash=0
end

movement_behaviors.player_input=function(e)
 local p=e.def.move.params
 if btn(0) then e.x-=p.speed end
 if btn(1) then e.x+=p.speed end
 if btn(2) then e.y-=p.speed end
 if btn(3) then e.y+=p.speed end
 e.x=mid(p.min_x,e.x,p.max_x)
 e.y=mid(p.min_y,e.y,p.max_y)
end

movement_behaviors.enemy_osc=function(e)
 local p=get_move_cfg(e).params
  local bx=e.state.base_x or p.start_x
  local by=e.state.base_y or p.start_y
 e.x=bx+sin(t*p.lr_speed)*p.lr_amp
 e.y=by+sin(t*p.bob_speed)*p.bob_amp
end

movement_behaviors.enemy_swoop_cycle=function(e)
 local p=get_move_cfg(e).params
 local s=e.state
 local px,py=e.x,e.y
 s.cycle_t+=1/60
 local frac=min(1,s.cycle_t/p.period)
 e.x=s.start_x+(s.far_x-s.start_x)*frac
 e.y=s.top_y-(s.mid_y-s.top_y)*sin(frac*0.5)
 local vx=e.x-px
 local vy=e.y-py
 if abs(vx)+abs(vy)>0 then
  s.facing_a=0.75-atan2(vy,vx)
 end
 if e.x<-16 or e.x>128 then
  e.alive=false
 end
end

movement_behaviors.tank_roll=function(e)
 local p=get_move_cfg(e).params
 e.y+=p.speed/60
 if e.y>128 then e.alive=false end
end

movement_behaviors.tank_turret_follow=function(e)
 local body=e.state.body_e
 if not body or not body.alive then
  e.alive=false
  return
 end
 e.x=body.x
 e.y=body.y
end

fire_behaviors.player_fan_button=function(e)
 if btnp(4) then
  fire_player_fan(e)
 end
end

fire_behaviors.enemy_mode_cycle=function(e)
 local p=get_fire_cfg(e).params
 local s=e.state
 local k=mode_keys[s.mode_i]
 s.fire_cd=max(0,s.fire_cd-1/60)
 if k=="aim" or k=="straight" then
  local nx,ny=aim_vec_from(e.x+p.spawn_x,e.y+p.spawn_y)
  s.facing_a=0.75-atan2(ny,nx)
 elseif k=="rot" then
  s.facing_a=s.spin_a
 elseif k=="wave" then
  local min_a=p.wave.min_deg/360
  local max_a=p.wave.max_deg/360
  s.spin_a=s.spin_a+s.wave_dir*p.wave.speed_deg/(360*p.wave.delay*60)
  if s.spin_a<min_a then
   s.spin_a=min_a
   s.wave_dir=1
  elseif s.spin_a>max_a then
   s.spin_a=max_a
   s.wave_dir=-1
  end
  s.facing_a=s.spin_a
 else
  s.facing_a=0.75
 end

  if s.fire_cd<=0 then
  mode_fire[k](e,p,s)
  s.fire_cd=p[k].delay
 end
end

draw_behaviors.enemy_rot=function(e)
 local a=(e.state.facing_a or 0.75)-0.75
 local cx=e.x+8
 local cy=e.y+4
 local ca,sa=cos(a),sin(a)
 for dy=-8,8 do
  for dx=-8,8 do
   local rx=dx*ca+dy*sa
   local ry=-dx*sa+dy*ca
   local spx=flr(rx+8)
   local spy=flr(ry+4)
   if spx>=0 and spx<=15 and spy>=0 and spy<=7 then
    local c=sget(spx<8 and 8+spx or 23-spx,spy)
    if c~=0 then pset(cx+dx,cy+dy,c) end
   end
  end
 end
end

draw_behaviors.cross_rot=function(e)
 local a=(e.state.facing_a or 0.75)-0.75
 local cx=e.x+16
 local cy=e.y+8
 local ca,sa=cos(a),sin(a)
 for dy=-18,18 do
  for dx=-18,18 do
   local rx=dx*ca+dy*sa
   local ry=-dx*sa+dy*ca
   local spx=flr(rx)
   local spy=flr(ry+8)
   if spx>=-16 and spx<=15 and spy>=0 and spy<=15 then
    -- mirror both wings around the right edge of sprites 8/24
    local c=sget(71-abs(spx),spy)
    if c~=0 then pset(cx+dx,cy+dy,c) end
   end
  end
 end
end

draw_behaviors.player_draw=function(e)
 if flr(t*60/3)%2==0 then
  pset(e.x+3,e.y+7,9)
  pset(e.x+4,e.y+7,9)
 else
  pset(e.x+3,e.y+7,0)
  pset(e.x+4,e.y+7,0)
 end
end


draw_behaviors.tank_body_draw=function(e)
 local bs=flr(t*3)%2==0 and 10 or 26
 spr(bs,e.x,  e.y)
 spr(bs,e.x+8,e.y,  1,1,true)
 spr(bs,e.x,  e.y+8,1,1,false,true)
 spr(bs,e.x+8,e.y+8,1,1,true, true)
 local te=e.state.turret_e
 if te and not te.alive then
  spr(12,e.x+4,e.y+4)
 end
end

draw_behaviors.tank_turret_draw=function(e)
 -- sprite 11 = sheet x 88..95 y 0..7
 -- rotate the single 8x8 sprite around the center of the
 -- green turret pixels while keeping the world-space pivot fixed
 local a=(e.state.turret_a or 0.25)-0.25
 local cx=e.x+8
 local cy=e.y+8
 local oy=-2
 local ca,sa=cos(a),sin(a)
  for dy=-5,5 do
  for dx=-5,5 do
   local rx=(dx+0.5)*ca+(dy+0.5)*sa
   local ry=-(dx+0.5)*sa+(dy+0.5)*ca
   local tx=flr(rx+3.5)
   local ty=flr(ry+4.5)
   if tx>=0 and tx<=7 and ty>=0 and ty<=7 then
    local c=sget(88+tx,ty)
    if c~=0 then pset(cx+dx,cy+dy+oy,c) end
   end
  end
 end
end

fire_behaviors.enemy_fire_forward=function(e)
 local p=get_fire_cfg(e).params
 local s=e.state
 s.fire_cd=(s.fire_cd or 0)-1/60
 if s.fire_cd>0 then return end
 s.fire_cd=p.delay
 local sx,sy=rotated_spawn(e,p)
 local fa=s.facing_a or 0.75
 local bs=get_bullet_style(e)
 add(bullets,{
  x=sx,y=sy,
  dx=cos(fa)*p.speed,
  dy=sin(fa)*p.speed,
  src="enemy",oc=bs.oc,ic=bs.ic
 })
end

fire_behaviors.tank_turret_fire=function(e)
 local p=get_fire_cfg(e).params
 local s=e.state
 s.fire_cd=(s.fire_cd or 0)-1/60
 -- aim turret toward player every frame
 local cx=e.x+8
 local cy=e.y+8
 local nx,ny=aim_vec_from(cx,cy)
 s.turret_a=0.75-atan2(ny,nx)
 if s.fire_cd>0 then return end
 -- fire one bullet from rotated gun tip
 s.burst_i=(s.burst_i or 0)+1
 local a=s.turret_a-0.25
 local ca,sa=cos(a),sin(a)
 local bs=get_bullet_style(e)
 add(bullets,{
  x=cx+8*sa,y=cy-8*ca,
  dx=cos(s.turret_a)*p.speed,
  dy=sin(s.turret_a)*p.speed,
  src="enemy",oc=bs.oc,ic=bs.ic
 })
 if s.burst_i>=p.burst_n then
  s.burst_i=0
  s.fire_cd=p.delay
 else
  s.fire_cd=p.burst_gap
 end
end

function update_entities()
 for e in all(entities) do
  if e.alive then
   local mv=movement_behaviors[get_move_cfg(e).type]
   if mv then mv(e) end
   if e.state.hit_flash>0 then e.state.hit_flash-=1 end
  end
 end

 for e in all(entities) do
  if e.alive then
   local fr=fire_behaviors[get_fire_cfg(e).type]
   if fr then fr(e) end
  end
 end
end

function cycle_enemy_modes_once()
 if not btnp(5) then return end
 for e in all(enemy_entities) do
  local f=get_fire_cfg(e)
  if e.alive and e.state and f and f.type=="enemy_mode_cycle" and f.params then
   local p=f.params
   local s=e.state
   s.mode_i=s.mode_i%#p.mode_labels+1
   if s.mode_i==5 then
    s.spin_a=(p.wave.min_deg+p.wave.max_deg)/720
    s.wave_dir=-1
   end
   s.fire_cd=0
  end
 end
 for i=#bullets,1,-1 do
  if bullets[i].src=="enemy" then deli(bullets,i) end
 end
end

function remove_dead_entities()
 for i=#entities,1,-1 do
  if not entities[i].alive then
   if entities[i]==player_e then
    player_e=nil
   end
   deli(entities,i)
  end
 end
 for i=#enemy_entities,1,-1 do
  if not enemy_entities[i].alive then
   deli(enemy_entities,i)
  end
 end
end

function spawn_side_enemy_at(slot)
 local e=spawn_entity("side",slot.x,start_y,{
  move=side_move_cfg,
  fire=side_fire_cfg
 })
 add(enemy_entities,e)
 slot.e=e
end

function spawn_tank_at(slot,sy)
 local bx=flr(rnd(113))
 local body=spawn_entity("tank_body",bx,sy or -16)
 local turret=spawn_entity("tank_turret",bx,sy or -16)
 body.state.turret_e=turret
 turret.state.body_e=body
 add(enemy_entities,body)
 add(enemy_entities,turret)
 slot.e=body
end

function tank_spawn_clear()
 for slot in all(tank_slots) do
  if slot.e and slot.e.alive then
   if slot.e.y<-16+tank_min_sep then return false end
  end
 end
 return true
end

function update_tank_respawn()
 for slot in all(tank_slots) do
  if (not slot.e) or (not slot.e.alive) then
   slot.cd-=1/60
   if slot.cd<=0 and tank_spawn_clear() then
    slot.cd=tank_respawn_delay_s
    spawn_tank_at(slot)
   end
  end
 end
end

function spawn_enemy_death_fx(e)
 local hb=e.def.hitboxes[1]
 local cx=e.x+hb.x+hb.w/2
 local cy=e.y+hb.y+hb.h/2
 local fx=e.def.death_fx
 spawn_hit_fx(cx,cy,fx.color,fx.max_r,fx.grow,false)
 for i=1,fx.spark_count do
  local ox=rnd(fx.spark_jitter*2)-fx.spark_jitter
  local oy=rnd(fx.spark_jitter*2)-fx.spark_jitter
  spawn_hit_fx(cx+ox,cy+oy,fx.spark_color,fx.spark_max_r,fx.spark_grow,false,true)
  spawn_spark_shards(cx+ox,cy+oy,fx.shards)
 end
end

function spawn_spark_shards(x0,y0,n)
 for i=1,n do
  local a=rnd(1)
  add(spark_shards,{
   x=x0,y=y0,
   dx=cos(a)*spark_shard_speed,
   dy=sin(a)*spark_shard_speed,
   life=spark_shard_life+flr(rnd(spark_shard_life_var*2))-spark_shard_life_var
  })
 end
end

function update_side_respawns()
 if not side_slots or #side_slots==0 then return end
 side_respawn_cd-=1/60
 if side_respawn_cd>0 then return end
 side_respawn_cd+=side_swoop_period
 for s in all(side_slots) do
  if (not s.e) or (not s.e.alive) then
   spawn_side_enemy_at(s)
  end
 end
end

function draw_entity(e)
 local flash=e.state.hit_flash>0
 if flash then for c=1,15 do pal(c,7) end end
 local dr=draw_behaviors[e.def.draw.type]
 if e.def.draw.replace then
  if dr then dr(e) end
 else
  for part in all(e.def.parts) do
   spr(
    part.spr,
    e.x+part.dx,
    e.y+part.dy,
    part.w or 1,
    part.h or 1,
    part.fx or false,
    part.fy or false
   )
  end
  if dr then dr(e) end
 end
 if flash then pal() end
end

function _init()
 t=0
 build_entity_defs()
 entities={}
 enemy_entities={}
 side_slots={}
 local center_i=flr((enemy_spawn_count+1)/2)
 for i=1,enemy_spawn_count do
  local ex=start_x+(i-(enemy_spawn_count+1)/2)*enemy_spawn_spacing
  local e=nil
  if i==center_i then
   e=spawn_entity("enemy",ex,start_y,{bullet_style={oc=8,ic=14}})
  else
   local slot={x=i<center_i and -8 or 128,e=nil}
   add(side_slots,slot)
   e=spawn_entity("side",ex,start_y,{move=side_move_cfg,fire=side_fire_cfg})
   slot.e=e
  end
  if e then add(enemy_entities,e) end
 end
 player_e=spawn_entity("player",56,96)
 tank_slots={}
 for i=0,2 do
  local slot={e=nil,cd=tank_respawn_delay_s}
  add(tank_slots,slot)
  spawn_tank_at(slot,-16-i*29)
 end
 bullets={}
 hit_fx={}
 spark_shards={}
 side_respawn_cd=side_swoop_period
end

function _update60()
 t=time()
 cycle_enemy_modes_once()
 update_side_respawns()
 update_tank_respawn()
 update_entities()

 for i=#bullets,1,-1 do
  local b=bullets[i]
  b.x+=b.dx
  b.y+=b.dy
  if b.seek then
   b.seek_t+=1
   if b.seek_t>seeker_delay and b.seek_t<=seeker_delay+seeker_dur then
    local tx,ty=get_player_target()
    local cross=b.seek_ndx*(ty-b.y)-b.seek_ndy*(tx-b.x)
    local turn=seeker_turn_rate*(cross>0 and -1 or 1)
    local c,s2=cos(turn),sin(turn)
    local nx2=b.seek_ndx*c-b.seek_ndy*s2
    local ny2=b.seek_ndx*s2+b.seek_ndy*c
    b.dx=nx2*b.seek_spd
    b.dy=ny2*b.seek_spd
    b.seek_ndx=nx2
    b.seek_ndy=ny2
   end
  end
  local hit=false
  if b.src=="enemy" and bullet_hits_player(b) then
   spawn_hit_fx(b.x,b.y,nil,nil,player_hit_fx_grow,false)
   if player_e then player_e.state.hit_flash=hit_flash_frames end
   hit=true
  elseif b.src=="player" then
   local hit_e=bullet_hits_enemy_any(b)
   if hit_e then
    spawn_hit_fx(b.x,b.y,nil,nil,nil,true)
    hit_e.hp-=1
    hit_e.state.hit_flash=hit_flash_frames
    if hit_e.hp<=0 then
     if hit_e.def.death_fx then spawn_enemy_death_fx(hit_e) end
     hit_e.alive=false
    end
    hit=true
   end
  end
  if hit or b.x<-bullet_cull_pad or b.x>128+bullet_cull_pad
        or b.y<-bullet_cull_pad or b.y>128+bullet_cull_pad then
   deli(bullets,i)
  end
 end

 for i=#hit_fx,1,-1 do
  local e=hit_fx[i]
  e.r+=e.g
  if e.r>=e.mr then
   deli(hit_fx,i)
  end
 end
 
 for i=#spark_shards,1,-1 do
  local s=spark_shards[i]
  s.x+=s.dx
  s.y+=s.dy
  s.life-=1
  if s.life<=0 then
   deli(spark_shards,i)
  end
 end
 remove_dead_entities()

end

function seeker_count()
 local n=0
 for b in all(bullets) do
  if b.seek then n+=1 end
 end
 return n
end

function get_player_target()
 if not player_e then return 64,64 end
 local hb=player_e.def.hitboxes[1]
 return player_e.x+hb.x+hb.w/2,player_e.y+hb.y+hb.h/2
end

function fire_enemy_fan(e,p,s)
 local fp=p.fan
 local bs=get_bullet_style(e)
 fire_arc_from(
  e.x+p.spawn_x,e.y+p.spawn_y,
  0,1,
  fp.bullets,fp.spread,fp.speed,
  s.a_alt_dir*fp.alt_deg,0,
  "enemy",bs.oc,bs.ic
 )
 s.a_alt_dir=-s.a_alt_dir
end

function fire_enemy_burst(e,p,_s)
 fire_burst_from(e.x+p.spawn_x,e.y+p.spawn_y,p.burst,get_bullet_style(e))
end

function rotated_spawn(e,p)
 local a=(e.state.facing_a or 0.75)-0.75
 local ca,sa=cos(a),sin(a)
 local scx=p.spawn_cx or 8
 local scy=p.spawn_cy or 4
 local ox=p.spawn_x-scx
 local oy=p.spawn_y-scy
 return e.x+scx+ox*ca-oy*sa,e.y+scy+ox*sa+oy*ca
end

function fire_enemy_spread(e,p,cfg,nx,ny)
 local bs=get_bullet_style(e)
 local sx,sy=rotated_spawn(e,p)
 fire_arc_from(sx,sy,nx,ny,cfg.bullets,cfg.spread,cfg.speed,0,cfg.jitter or 0,"enemy",bs.oc,bs.ic)
end

function fire_enemy_aimed(e,p,_s)
 local sx,sy=rotated_spawn(e,p)
 fire_enemy_spread(e,p,p.aim,aim_vec_from(sx,sy))
end

function fire_enemy_rotating(e,p,s)
 local bs=get_bullet_style(e)
 local sx,sy=rotated_spawn(e,p)
 add(bullets,{
  x=sx,y=sy,
  dx=cos(s.spin_a)*aim_speed,
  dy=sin(s.spin_a)*aim_speed,
  src="enemy",oc=bs.oc,ic=bs.ic
 })
 s.spin_a=(s.spin_a-p.rot.step_deg/360)%1
end

function fire_enemy_wave(e,p,s)
 fire_enemy_spread(e,p,{bullets=p.aim.bullets,spread=p.aim.spread,speed=p.aim.speed},cos(s.spin_a),sin(s.spin_a))
end

function fire_enemy_straight_group(e,p,_s)
 local sp=p.straight
 local sx,sy=rotated_spawn(e,p)
 local nx,ny=aim_vec_from(sx,sy)
 local bs=get_bullet_style(e)
 local half=(sp.spread_count-1)/2
 for i=0,sp.spread_count-1 do
  local off=(i-half)*sp.spread_angle/360
  local c=cos(off) local s2=sin(off)
  fire_straight_from_cfg(sx,sy,nx*c-ny*s2,nx*s2+ny*c,sp,bs.oc,bs.ic)
 end
end

function fire_enemy_seekers(e,p,_s)
 local sp=p.seek
 local sx=e.x+p.spawn_x
 local sy=e.y+p.spawn_y
 local avail=sp.max-seeker_count()
 if avail<=0 then return end
 local n=min(sp.n,avail)
 local nx,ny=aim_vec_from(sx,sy)
 local half=(n-1)/2
 for i=0,n-1 do
  local off=n>1 and (i-half)*sp.spread/((n-1)*360) or 0
  local c,s2=cos(off),sin(off)
  local bx=nx*c-ny*s2
  local by=nx*s2+ny*c
  add(bullets,{
   x=sx,y=sy,
   dx=bx*sp.initial_speed,
   dy=by*sp.initial_speed,
   src="enemy",oc=8,ic=2,
   seek=true,seek_t=0,
   seek_spd=sp.speed,
   seek_ndx=bx,seek_ndy=by
  })
 end
end

mode_fire={
 fan=fire_enemy_fan,
 burst=fire_enemy_burst,
 aim=fire_enemy_aimed,
 rot=fire_enemy_rotating,
 wave=fire_enemy_wave,
 straight=fire_enemy_straight_group,
 seek=fire_enemy_seekers
}

-- shared burst spawner used by all three burst fire behaviors
function fire_burst_from(sx,sy,p,bs)
 for i=1,p.bullets do
  if #bullets>=max_bullets then break end
  local spd=p.speed*(0.7+rnd(0.6))
  local a=0.25+(rnd(p.spread*2)-p.spread)/360
  add(bullets,{
   x=sx,y=sy,
   dx=cos(a)*spd,
   dy=abs(sin(a)*spd),
   src="enemy",oc=bs.oc,ic=bs.ic
  })
 end
end

-- returns unit vector from (sx,sy) toward player hitbox center
function aim_vec_from(sx,sy)
 local tx,ty=get_player_target()
 local vx=tx-sx local vy=ty-sy
 local d=max(0.001,sqrt(vx*vx+vy*vy))
 return vx/d,vy/d
end

function fire_arc_from(sx,sy,nx,ny,n,spread,speed,center_deg,jitter_deg,src,oc,ic)
 local step=n>1 and spread/(n-1) or 0
 for i=1,n do
  if #bullets>=max_bullets then break end
  local off_deg=-spread/2+(i-1)*step+center_deg
  if jitter_deg>0 then off_deg+=rnd(jitter_deg*2)-jitter_deg end
  local a=off_deg/360
  local c=cos(a)
  local s=sin(a)
  add(bullets,{
   x=sx,y=sy,
   dx=(nx*c-ny*s)*speed,
   dy=(nx*s+ny*c)*speed,
   src=src,oc=oc,ic=ic
  })
 end
end

function fire_player_fan(e)
 local pf=player_e and player_e.def.fire.params or {
  bullets=player_fan_bullets,spread=player_fan_spread,speed=player_fan_speed,spawn_x=player_fan_spawn_x,spawn_y=player_fan_spawn_y
 }
 local x0=player_e and player_e.x or 56
 local y0=player_e and player_e.y or 96
 local oc=player_bullet_outer_color
 local ic=player_bullet_inner_color
 if e then
  x0=e.x
  y0=e.y
  pf=e.def.fire.params
  local bs=get_bullet_style(e)
  oc=bs.oc
  ic=bs.ic
 end
 fire_arc_from(
  x0+pf.spawn_x,y0+pf.spawn_y,
  0,-1,
  pf.bullets,pf.spread,pf.speed,
  0,0,"player",oc,ic)
end

-- fires one straight salvo along a pre-computed unit direction
function fire_straight_from_cfg(sx,sy,nx,ny,cfg,oc,ic)
 local n=cfg.bullets
 local spd_step=(n>1) and (cfg.max_speed-cfg.min_speed)/(n-1) or 0
 for i=0,n-1 do
  if #bullets>=max_bullets then break end
  local spd=cfg.max_speed-i*spd_step
  add(bullets,{
   x=sx,y=sy,
   dx=nx*spd,
   dy=ny*spd,
   src="enemy",oc=oc,ic=ic
  })
 end
end

function enemy_mode_label()
 for e in all(enemy_entities) do
  local f=get_fire_cfg(e)
  if e.alive and e.state and f and f.type=="enemy_mode_cycle" and f.params then
   return f.params.mode_labels[e.state.mode_i] or "?"
  end
 end
 return "?"
end

function _draw()
 cls(0)
 for e in all(entities) do
  if e.alive and e~=player_e then
   draw_entity(e)
  end
 end
 if player_e and player_e.alive then
  draw_entity(player_e)
 end

 for b in all(bullets) do
  local bx=flr(b.x)
  local by=flr(b.y)
  circfill(bx,by,bullet_outer_radius,b.oc)
  circfill(bx,by,bullet_inner_radius,b.ic)
 end
 
 for s in all(spark_shards) do
  pset(flr(s.x),flr(s.y),spark_shard_color)
 end

 for e in all(hit_fx) do
  if not e.top then
   circfill(e.x,e.y,e.r,e.c)
  end
 end
 for e in all(hit_fx) do
  if e.top then
   circfill(e.x,e.y,e.r,e.c)
  end
 end

 if show_perf then
  local cpu_now=flr(stat(1)*100)
  rectfill(0,0,127,5,1)
  print("cpu:"..cpu_now.."% m:"..enemy_mode_label(),1,1,7)
 end
end

-- shared AABB+circle overlap test used by bullet_hits_player and bullet_hits_enemy
function bullet_hits_rect(b,x0,y0,x1,y1)
 local qx=mid(x0,b.x,x1)
 local qy=mid(y0,b.y,y1)
 local dx=b.x-qx
 local dy=b.y-qy
 return dx*dx+dy*dy<=bullet_outer_radius*bullet_outer_radius
end

function bullet_hits_player(b)
 return bullet_hits_entity(b,player_e)
end


function bullet_hits_enemy_any(b)
 for e in all(enemy_entities) do
  if e.alive and bullet_hits_entity(b,e) then
   return e
  end
 end
 return nil
end

function bullet_hits_entity(b,e)
 if not e or not e.alive then return false end
 if e.state.turret_e and e.state.turret_e.alive then return false end
 for hb in all(e.def.hitboxes) do
  if bullet_hits_rect(
   b,
   e.x+hb.x,
   e.y+hb.y,
   e.x+hb.x+hb.w-1,
   e.y+hb.y+hb.h-1
  ) then
   return true
  end
 end
 return false
end

-- jitter=true adds enemy-hit scatter offset; jitter=false for player-hit (centered)
-- top=true draws the effect after base hit_fx pass
function spawn_hit_fx(bx,by,c,max_r,grow,jitter,top)
 local ox,oy=0,0
 if jitter then
  ox=flr(rnd(5))-2
  oy=-flr(rnd(3))
 end
 add(hit_fx,{
  x=bx+ox,y=by+oy,
  r=0,
  c=c or hit_fx_color,
  mr=max_r or hit_fx_max_r,
  g=grow or hit_fx_grow,
  top=top or false
 })
end
__gfx__
00000000000000550000000000000000000000000000000000044000000077770000007700000000000000000005500000000000000000000000000000000000
00000000000000050000000000000000000000000bbbbb00b034430b00774444777707b300000000000000000005500000000000000000000000000000000000
0070070000666665000ee00000000000000000000b333bbb3334430307444114444477b300000000000099990005500000000000000000000000000000000000
000770000067776600e88e0000000000000000000b3333333334433374411ffefff4447300000000011999dd0065560000000000000000000000000000000000
000770000066777600e88e0000000000000000000bb3388883b88b380741ffe8eff9344b000000000559dddd066bb66000000000000000000000000000000000
0070070000066676000ee000000000000000000000bb333883b88b380744fffeff9a334b000000000119dddd066bb66000000000000000000000000000000000
0000000000000666000000000000000000000000000bb33333b88b330074444fff9a3000000000000559dddd0066660000000000000000000000000000000000
00000000000000060000000000000000000000000000bbbbb3b88b3b000777774f9a00dd000000000119dddd0006600000000000000000000000000000000000
00000000000550000000000000000000000000000000000003dbd30000000000744a0ddf00000000000000000000000000000000000000000000000000000000
00000000000cc0000000000000000000000000000000000003ddd3000000000007444fcf00000000000000000000000000000000000000000000000000000000
00000000000cc00000000000000000000000000000000000003d300000000000007744fc00000000000099990000000000000000000000000000000000000000
000005550055550000000000000000000000000000000000003b3000000000000000744500000000055999dd0000000000000000000000000000000000000000
00055666005555000000000000000000000000000000000000030000000000000000074c000000000119dddd0000000000000000000000000000000000000000
055555550065560000000000000000000000000000000000000000000000000000000065000000000559dddd0000000000000000000000000000000000000000
000000000065560000000000000000000000000000000000000000000000000000000075000000000119dddd0000000000000000000000000000000000000000
000000110060060000000000000000000000000000000000000000000000000000000007000000000559dddd0000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000c0000c00000c000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000c000cc0c00cc000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000c000c00000c00000c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000cc0c00c00cccc00c0c000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000c0c00c00c00c0c00c000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000ccc0cc00c00c0ccc0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000cc00c0000cc00c00c000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000cc1000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000ccccc0000000000000000000000000000c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000c0000cc00cc000ccc000c00a0aa000000c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00cc00000c0cc000cc0cc00c90aa70000000c0000cc000c00ccc0000000000000000000000000000000000000000000000000000000000000000000000000000
0cc000000ccc000cc00cc0cc09799a000cccc00cc00c00cccc000000000000000000000000000000000000000000000000000000000000000000000000000000
cccccc0000cc000ccccc00c099777900c0cc00cc000c00cc00000000000000000000000000000000000000000000000000000000000000000000000000000000
c00000000cccc00c000000c07a779a0c000c00c0ccc000c000000000000000000000000000000000000000000000000000000000000000000000000000000000
cc000000cc00cc0c00000cc009a9a90c00cc00c000000c0000000000000000000000000000000000000000000000000000000000000000000000000000000000
00ccccc00000000000000c00009a9000ccc0000cccc00c0000000000000000000000000000000000000000000000000000000000000000000000000000000000
__label__
11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
11771777171711111711171711111777111117711777171711111111111111111111111111111111111111111111111111111111111111111111111111111111
17111717171711711711111711111777117111711717111711111111111111111111111111111111111111111111111111111111111111111111111111111111
17111777171711111777117111111717111111711777117111111111111111111111111111111111111111111111111111111111111111111111111111111111
17111711171711711717171111111717117111711717171111111111111111111111111111111111111111111111111111111111111111111111111111111111
11771711117711111777171711111717111117771777171711111111111111111111111111111111111111111111111111111111111111111111111111111111
11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111
18881111188818881111188811111888111118881111181818881818188811111111111111111111111111111111111111111111111111111111111111111111
18181181111818111111181111811818111118881181181818181818181111111111111111111111111111111111111111111111111111111111111111111111
18881111118818881111188111111818111118181111181818881818188111111111111111111111111111111111111111111111111111111111111111111111
18111181111811181111181111811818111118181181188818181888181111111111111111111111111111111111111111111111111111111111111111111111
18111111188818881111188811111888111118181111188818181181188811111111111111111111111111111111111111111111111111111111111111111111
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000555500000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000055000000000000000000000000000000
000000000000000e0000000000000000000000000000000000000000000000000000000000000000000000000006666655666660000000000000000000000000
00000000000000e8e000000000000000000000000000000000000000000000000000000000000000000000000006777666677760000000000000000000000000
000000000000000e0000000000000000000000000000000000000000000000000000000000000000000000000006677766777660000000000000000000000000
000000000000000e0000000000000000000e00000000000000000000000000000000000000000000000000000000666766766600000000000000000000000000
00000000000000e8e00000000000000000e8e0000000000000000000000000000000000000000000000000000000006666660000000000000000000000000000
000000000000000e0000000000000000000e00000000000000000000000000000000000000000000000000000000000066000000000000000000000000000000
00000000000000e8e00000000000000000e8e0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000e0000000000000000000e0000000000000000000000000000000000000000000000000000000000e000000000000000000000000000000000
00000000000000e8e00000000000000000e8e00000000000000000000000000000000000000000000000000000000eee00000000000000000000000000000000
000000000000000e0000000000000000000e000000000000000000000000000000000000000000000000000000000ee8e0000000000000000000000000000000
000000000000000e000000000000000000e8e000000000000000000000000000000000000000000000000000000000ee00000000000000000000000000000000
00000000000000e8e000000000000000000e00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000e000000000000000000e8e0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000e8e000000000000000000e00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000e000000000000000000e8e0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000e0000000000000000000e00000000000000000000e000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000000eee000000000000000000eee00000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000000e8e000000000000000000eeee0000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000eee000000000000000000eee0000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000e8e000000000000000000ee8e000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000e00000000000000000000ee0000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000e8e0000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000e8e000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000000000000000000000e0000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
e0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000e
000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000e8
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000055000000000000000000000e
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc0000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000cc0000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000005555555555000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000556665555666550000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000055555556556555555500000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000006556000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000116006110000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000e00000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000e8e0000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000e00000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

__sfx__
0006000018750070500d050100500c05012150161501615016150121500615007150091500c150101500d150071500b1500e1500f1500c150091500c1500c1500d0500f050190502975000000000000000000000
690800000112200000031200000004120000000112000000031200000004120040000612000000031200000008120000000412000000061200000003120000000412000000011200000003120000000012000000
311000000100000000030000000004000040000600000000030000000008000000000400000000060000000003000000000400000000010000000003000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
682000001895000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__music__
00 01024344

