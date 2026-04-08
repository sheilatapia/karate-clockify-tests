Feature: CRUD completo de Time Entries en Clockify

    Background:
        * def utils     = call read('classpath:common/utils.js')
        * def startTime = utils.startTime
        * def endTime   = utils.endTime
        * def testData  = read('classpath:testdata/time-entry-data.json')

        * def userInfo  = call read('classpath:common/get-user-info.feature')
        * def userId    = userInfo.userId
        * def wsId      = userInfo.workspaceId

        * karate.log('workspaceId:', wsId)
        * karate.log('userId:', userId)

    # -------------------------------------------------------
    Scenario: 1 - Listar time entries existentes
    # -------------------------------------------------------
        Given url baseUrl + '/workspaces/' + wsId + '/user/' + userId + '/time-entries'
        When method GET
        Then status 200
        And match response == '#array'HEIL
        * karate.log('Total time entries:', response.length)

    # -------------------------------------------------------
    Scenario: 2 - Flujo CRUD completo sobre un mismo time entry
    # -------------------------------------------------------

        # PASO 1: CREAR (POST)
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201

        * def timeEntryId = response.id
        * karate.log('Time entry creado con ID:', timeEntryId)

        # Validaciones de schema del POST
        And match response.id           == '#notnull'
        And match response.description  == '#notnull'
        And match response.billable     == '#boolean'
        And match response.timeInterval == '#object'
        And match response.description  == testData.create.description
        And match response.billable     == true

        # PASO 2: CONSULTAR (GET)
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 200
        And match response.id          == timeEntryId
        And match response.description == testData.create.description
        And match response.billable    == true
        * karate.log('Time entry consultado OK')

        # PASO 3: ACTUALIZAR (PUT)
        * def updatePayload = testData.update
        * set updatePayload.start     = startTime
        * set updatePayload.end       = endTime
        * set updatePayload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        And request updatePayload
        When method PUT
        Then status 200
        And match response.id          == timeEntryId
        And match response.description == testData.update.description
        * karate.log('Time entry actualizado OK')

        # PASO 4: VERIFICAR ACTUALIZACIÓN (GET)
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 200
        And match response.description == testData.update.description
        * karate.log('Actualización verificada OK')

        # PASO 5: ELIMINAR (DELETE)
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method DELETE
        Then status 204
        * karate.log('Time entry eliminado OK')