package com.clockify;

import com.intuit.karate.junit5.Karate;

class KarateRunner {

    @Karate.Test
    Karate testAll() {
        return Karate.run().relativeTo(getClass());
    }

    @Karate.Test
    Karate testCRUD() {
        return Karate.run("classpath:features/timeentries/crud-time-entries")
                     .relativeTo(getClass());
    }
}