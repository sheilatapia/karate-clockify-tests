function fn() {
    var env = karate.env || 'dev';
    karate.log('Ambiente activo:', env);

    var config = {
        env: env,
        baseUrl: 'https://api.clockify.me/api/v1',
        apiKey:      'NWRkYTNjOWItZDllNC00Mjk2LWI0ODYtMmU1ZTcwZDM2MGM4',
        workspaceId: '69d66f27f6b2e1b08d243767',
        projectId:   '69d66f80d662e09b7952a8fa'
    };

    karate.configure('connectTimeout', 10000);
    karate.configure('readTimeout',    10000);
    karate.configure('ssl', true);

    karate.configure('headers', {
        'Content-Type': 'application/json',
        'x-api-key': config.apiKey
    });

    return config;
}