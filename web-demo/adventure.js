import {load} from './shared.js';

export const description={
  pt:'Versão para navegador com as três fases do projeto. Use ← → para andar e Espaço para pular. Alcance o portal verde.',
  en:'Browser adaptation with all three levels. Move with ← → and jump with Space. Reach the green portal.'
};

export async function mount(panel,pt,signal){
  const levels=await load('levels.json',signal);
  panel.innerHTML=`
    <div class="row"><strong></strong><span class="score"></span><button class="restart">${pt?'Reiniciar':'Restart'}</button></div>
    <canvas width="800" height="540" tabindex="0" aria-label="${pt?'Aventura 2D':'2D Adventure'}"></canvas>
    <div class="controls">
      <button data-key="ArrowLeft" aria-label="${pt?'Esquerda':'Left'}">←</button>
      <button data-key="ArrowRight" aria-label="${pt?'Direita':'Right'}">→</button>
      <button data-key="Space">${pt?'Pular':'Jump'} ↑</button>
    </div>`;
  const canvas=panel.querySelector('canvas');
  const ctx=canvas.getContext('2d');
  const hud=panel.querySelector('.score');
  const title=panel.querySelector('strong');
  const keys=new Set();
  let index,level,player,score,lives,finished,elapsed;
  let previous=0;
  let frame;
  let jump=false;
  let record=Number(localStorage.getItem('portfolio-adventure-record'))||0;

  function spawn(){
    const [x,y]=level.spawn;
    player={x,y,vy:0,grace:0,safe:1};
  }

  function startLevel(){
    level=structuredClone(levels[index]);
    elapsed=0;
    title.textContent=(index+1)+'/3 · '+level.name;
    spawn();
    updateScore();
  }

  function updateScore(){
    if(score>record){
      record=score;
      localStorage.setItem('portfolio-adventure-record',record);
    }
    hud.textContent='♥ '+lives+' · '+score+' · '+(pt?'Recorde':'Best')+' '+record;
  }

  function reset(){
    index=score=0;
    lives=3;
    finished='';
    keys.clear();
    jump=false;
    startLevel();
    canvas.focus({preventScroll:true});
  }

  function damage(){
    lives--;
    updateScore();
    if(lives===0) finished=pt?'Fim de jogo':'Game over';
    else spawn();
  }

  function step(dt){
    elapsed+=dt;
    const p=player;
    const direction=Number(keys.has('ArrowRight'))-Number(keys.has('ArrowLeft'));
    p.x=Math.max(14,Math.min(level.width-14,p.x+direction*280*dt));
    p.grace-=dt;
    p.safe-=dt;
    if(jump && p.grace>0){
      p.vy=-560;
      p.grace=0;
    }
    jump=false;
    const bottom=p.y+20;
    p.vy+=1500*dt;
    p.y+=p.vy*dt;
    for(const [x,y,w] of level.platforms){
      if(p.x+14>x && p.x-14<x+w && bottom<=y && p.y+20>=y){
        p.y=y-20;
        p.vy=0;
        p.grace=.12;
      }
    }
    if(p.y>560) return damage();
    level.coins=level.coins.filter(([x,y])=>{
      if(Math.abs(p.x-x)>25 || Math.abs(p.y-y)>30) return true;
      score+=100;
      updateScore();
      return false;
    });
    for(const enemy of level.enemies){
      const [x,y]=enemy.pos;
      enemy.pos[0]+=enemy.speed*dt;
      if(enemy.pos[0]<enemy.min_x || enemy.pos[0]>enemy.max_x) enemy.speed*=-1;
      if(Math.abs(p.x-x)>30 || Math.abs(p.y-y)>36) continue;
      if(p.vy>0 && bottom<=y-12){
        level.enemies.splice(level.enemies.indexOf(enemy),1);
        p.vy=-380;
        score+=200;
        updateScore();
        break;
      }
      if(p.safe<=0) return damage();
    }
    const [gx,gy]=level.goal;
    if(Math.abs(p.x-gx)<38 && Math.abs(p.y-gy)<60){
      score+=Math.floor(500*Math.min(1,Math.max(0,(level.par_time-elapsed)/60)));
      updateScore();
      index++;
      if(index===levels.length) finished=pt?'Você venceu!':'You won!';
      else startLevel();
    }
  }

  function rect(color,x,y,w,h){
    ctx.fillStyle=color;
    ctx.fillRect(x,y,w,h);
  }

  function draw(){
    const camera=Math.min(level.width-canvas.width,Math.max(0,player.x-300));
    rect('#172635',0,0,800,540);
    ctx.save();
    ctx.translate(-camera,0);
    for(const [x,y,w,h] of level.platforms){
      rect('#43586b',x,y,w,h);
      rect('#92b0b7',x,y,w,5);
    }
    const [gx,gy]=level.goal;
    rect('#d1ff54',gx-24,gy-40,48,80);
    rect('#244a37',gx-18,gy-34,36,74);
    for(const [x,y] of level.coins){
      ctx.fillStyle='#ffcc50';
      ctx.beginPath();
      ctx.arc(x,y+Math.sin(elapsed*4)*4,10,0,Math.PI*2);
      ctx.fill();
    }
    for(const {pos:[x,y]} of level.enemies){
      rect('#ff746e',x-16,y-16,32,32);
      rect('#111',x-9,y-6,5,5);
      rect('#111',x+4,y-6,5,5);
    }
    ctx.globalAlpha=player.safe>0 ? .65 : 1;
    rect('#54baff',player.x-14,player.y-20,28,40);
    rect('white',player.x+2,player.y-12,8,8);
    ctx.restore();
    if(finished){
      rect('#0b0d10cc',0,0,800,540);
      ctx.font='bold 36px sans-serif';
      ctx.textAlign='center';
      ctx.fillStyle='white';
      ctx.fillText(finished,400,270);
    }
  }

  function tick(time){
    if(panel.closest('[hidden]')){
      keys.clear();
      jump=false;
    }else if(!finished){
      const dt=Math.min((time-previous)/1000,.05);
      for(let i=0;i<4 && !finished;i++) step(dt/4);
      draw();
    }
    previous=time;
    frame=requestAnimationFrame(tick);
  }

  function press(key){
    if(key==='Space' && !keys.has(key)) jump=true;
    keys.add(key);
  }

  const game=panel.closest('#project-demo');
  game.addEventListener('keydown',event=>{
    if(panel.closest('[hidden]') || !['ArrowLeft','ArrowRight','Space','ArrowUp'].includes(event.code)) return;
    if(event.code==='Space' && event.target.tagName==='BUTTON') return;
    event.preventDefault();
    press(event.code==='ArrowUp'?'Space':event.code);
  },{signal});
  game.addEventListener('keyup',event=>keys.delete(event.code==='ArrowUp'?'Space':event.code),{signal});
  window.addEventListener('blur',()=>keys.clear(),{signal});
  for(const button of panel.querySelectorAll('[data-key]')){
    button.onpointerdown=event=>{
      button.setPointerCapture(event.pointerId);
      press(button.dataset.key);
      canvas.focus({preventScroll:true});
    };
    button.onlostpointercapture=()=>keys.delete(button.dataset.key);
  }
  panel.querySelector('.restart').onclick=reset;
  reset();
  frame=requestAnimationFrame(tick);
  signal.addEventListener('abort',()=>cancelAnimationFrame(frame),{once:true});
}
