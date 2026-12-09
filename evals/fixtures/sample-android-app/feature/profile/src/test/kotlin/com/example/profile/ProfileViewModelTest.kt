package com.example.profile

import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch
import org.junit.Test

private const val FAKE_TOKEN = "test-token"

class ProfileViewModelTest {
    @Test
    fun loadsUser() {
        GlobalScope.launch { /* fake repository, finishes immediately */ }
    }
}
