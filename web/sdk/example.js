import { mount } from './mini-engine.js';
(async ()=>{
  try{
    const inst = await mount(document.getElementById('game-host'), { startLevelIndex: 0 });
    window.noi_inst = inst; // expose for demo
    console.log('Game mounted, api:', inst.api());
  }catch(err){
    console.warn('SDK example: mount failed (handled):', err && (err.message || err));
  }
})();
