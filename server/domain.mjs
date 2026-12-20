export const schema = {
  "events": {
    "id": "string",
    "name": "string",
    "date": "string",
    "capacity": "number"
  },
  "tickets": {
    "id": "string",
    "eventId": "string",
    "name": "string",
    "code": "string",
    "checkedIn": "boolean"
  }
}
export const example = {
  "events": [
    {
      "id": "e1",
      "name": "Taller",
      "date": "2026-12-16",
      "capacity": 1
    }
  ],
  "tickets": [
    {
      "id": "t1",
      "eventId": "e1",
      "name": "Invitado",
      "code": "EJEMPLO-01",
      "checkedIn": false
    }
  ]
}
export const invalidExample = {...example, tickets:[...example.tickets,{...example.tickets[0],id:"t2",code:"EJEMPLO-02"}]}

function validDay(d){
  const date=new Date(d+'T00:00:00Z')
  return /^\d{4}-\d{2}-\d{2}$/.test(d) && Number.isFinite(+date) && date.toISOString().slice(0,10)===d
}

export function validate({events,tickets}){
  if(events.some(e=> !e.name.trim() || !Number.isInteger(e.capacity) || e.capacity<1 || !validDay(e.date))) return 'Revisa el nombre, la fecha y el aforo.'
  if(events.some(e=>tickets.filter(t=>t.eventId===e.id).length>e.capacity))return 'No quedan cupos disponibles.'
  if(new Set(tickets.map(t=>t.code)).size!==tickets.length)return 'Hay entradas duplicadas.'
  if(tickets.some(t=>!t.name.trim()||!t.code.trim()||!events.some(e=>e.id===t.eventId)))return 'Revisa los datos de la entrada.'
}
