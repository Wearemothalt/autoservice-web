/// <reference path="../pb_data/types.d.ts" />
migrate((app) => {
  const collection = app.findCollectionByNameOrId("pbc_391356627")

  // update collection data
  unmarshal({
    "name": "users"
  }, collection)

  return app.save(collection)
}, (app) => {
  const collection = app.findCollectionByNameOrId("pbc_391356627")

  // update collection data
  unmarshal({
    "name": "Polzovateli"
  }, collection)

  return app.save(collection)
})
