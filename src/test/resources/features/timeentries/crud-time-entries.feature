Feature: CRUD completo de Time Entries

    Background:
        * def utils     = read('classpath:common/utils.js')
        * def testData  = read('classpath:testdata/time-entry-data.json')

        # Timestamps dinámicos para hoy
        * def startTime = utils.getTimestamp(9)
        * def endTime   = utils.getTimestamp(18)

        # Obtener userId y workspaceId dinámicamente
        * def userInfo    = call read('classpath:common/get-user-info.feature')
        * def userId      = userInfo.userId
        * def wsId        = userInfo.workspaceId

        * karate.log('workspaceId:', wsId)
        * karate.log('userId:', userId)

    # -------------------------------------------------------
    Scenario: 1 - Listar time entries existentes
    # -------------------------------------------------------
        Given url baseUrl + '/workspaces/' + wsId + '/user/' + userId + '/time-entries'
        When method GET
        Then status 200
        And match response == '#array'
        * karate.log('Total time entries:', response.length)

    # -------------------------------------------------------
    Scenario: 2 - Crear un nuevo time entry
    # -------------------------------------------------------
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201

        # Validaciones de schema
        And match response.id           == '#notnull'
        And match response.description  == '#notnull'
        And match response.billable     == '#boolean'
        And match response.timeInterval == '#object'

        # Validaciones de datos enviados
        And match response.description == testData.create.description
        And match response.billable    == true

        * def createdId = response.id
        * karate.log('Time entry creado con ID:', createdId)

    # -------------------------------------------------------
    Scenario: 3 - Obtener el time entry creado
    # -------------------------------------------------------
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201
        * def timeEntryId = response.id

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 200
        And match response.id          == timeEntryId
        And match response.description == testData.create.description
        And match response.billable    == true

    # -------------------------------------------------------
    Scenario: 4 - Actualizar un time entry existente
    # -------------------------------------------------------
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201
        * def timeEntryId = response.id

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

    # -------------------------------------------------------
    Scenario: 5 - Eliminar un time entry
    # -------------------------------------------------------
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201
        * def timeEntryId = response.id

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method DELETE
        Then status 200

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 404

    # -------------------------------------------------------
    Scenario: 6 - Flujo end-to-end completo (Happy Path)
    # -------------------------------------------------------
        * karate.log('== INICIO FLUJO E2E ==')

        # PASO 1: Listar entries iniciales
        Given url baseUrl + '/workspaces/' + wsId + '/user/' + userId + '/time-entries'
        When method GET
        Then status 200
        * karate.log('Entries antes:', response.length)

        # PASO 2: Crear
        * def payload = testData.create
        * set payload.start     = startTime
        * set payload.end       = endTime
        * set payload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries'
        And request payload
        When method POST
        Then status 201
        * def timeEntryId = response.id
        * karate.log('Creado ID:', timeEntryId)

        # PASO 3: Verificar creación
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 200
        And match response.id == timeEntryId

        # PASO 4: Actualizar
        * def updatePayload = testData.update
        * set updatePayload.start     = startTime
        * set updatePayload.end       = endTime
        * set updatePayload.projectId = projectId

        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        And request updatePayload
        When method PUT
        Then status 200
        And match response.description == testData.update.description

        # PASO 5: Verificar actualización
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 200
        And match response.description == testData.update.description

        # PASO 6: Eliminar
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method DELETE
        Then status 200

        # PASO 7: Verificar eliminación
        Given url baseUrl + '/workspaces/' + wsId + '/time-entries/' + timeEntryId
        When method GET
        Then status 404

        * karate.log('== FIN FLUJO E2E - TODO OK ==')