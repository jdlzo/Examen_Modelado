import {test} from 'node:test'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {Script} from 'node:vm'
const html = readFileSync('generador.html', 'utf8')
const scripts = Array.from(html.matchAll(/<script>([\s\S]*?)<\/script>/g), m => m[1])
test('La interfaz contiene scripts válidos', () => {
  assert.ok(scripts.length > 0)
  for (const content of scripts) new Script(content)
})
test('Dos textos distintos producen matrices QR distintas', () => {
  const env = {}
  new Script(scripts[0]).runInNewContext(env, {timeout: 1500})
  function encode(text) {
    const code = new env.QRCode(-1, env.QRErrorCorrectLevel.M)
    code.addData(text)
    code.make()
    const size = code.getModuleCount()
    assert.equal(size, 21)
    assert.ok(code.isDark(0, 0))
    assert.ok(!code.isDark(1, 1))
    return Array.from({length: size}, (_, row) =>
      Array.from({length: size}, (_, col) => code.isDark(row, col)))
  }
  assert.notDeepEqual(encode('Hola'), encode('Mundo'))
  assert.match(html, /id="preview"/)
})

