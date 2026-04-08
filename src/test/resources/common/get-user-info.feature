@ignore
Feature: Obtener información del usuario autenticado

    Scenario: GET /user
        Given url baseUrl + '/user'
        When method GET
        Then status 200
        And match response.id == '#notnull'
        And match response.activeWorkspace == '#notnull'

        * def userId      = response.id
        * def workspaceId = response.activeWorkspace
        * karate.log('userId obtenido:', userId)
        * karate.log('workspaceId obtenido:', workspaceId)