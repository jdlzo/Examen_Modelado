// Solo la versión que superó la integración continua en main puede pasar a producción.
import {setTimeout as wait} from 'node:timers/promises'
const {VERCEL_GIT_COMMIT_SHA:sha,VERCEL_ENV:env} = process.env
const repo='israelgo93/is505-qr'
if (env==='production') {
  if(!/^[a-f0-9]{40}$/.test(sha||'')) throw new Error('Producción necesita una revisión de Git verificable.')
  const endpoint='https://api.github.com/repos/'+repo+'/actions/workflows/ci.yml/runs?event=push&head_sha='+sha+'&per_page=1'
  let ok=false
  for(let tries=0;tries<17;tries++){
    await wait(tries===0?3500:9500)
    let res
    try { res = await fetch(endpoint,{headers:{'User-Agent':'is505-ci-check','Accept':'application/vnd.github+json'},signal:AbortSignal.timeout(7000)}) }
    catch { continue }
    if(!res.ok){console.log('GitHub Actions HTTP',res.status);continue}
    const run=(await res.json()).workflow_runs?.[0]
    if(!run || run.head_sha!==sha || run.head_branch!=='main')continue
    console.log('Actions',run.html_url,run.status,run.conclusion||'')
    if(run.status==='completed'){
      if(run.conclusion!=='success')throw new Error('La integración continua no pasó. Producción mantiene la versión anterior.')
      ok=true
      break
    }
  }
  if(!ok)throw new Error('No se pudo confirmar una prueba correcta para esta revisión.')
  console.log('Revisión apta para producción',sha)
}
