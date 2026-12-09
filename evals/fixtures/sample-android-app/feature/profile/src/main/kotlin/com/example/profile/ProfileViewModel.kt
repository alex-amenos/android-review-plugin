package com.example.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.User
import com.example.data.UserRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.launch
import java.io.File

class ProfileViewModel(private val repository: UserRepository) : ViewModel() {

    val state = MutableStateFlow<User?>(null)

    fun load(id: String) {
        viewModelScope.launch {
            val cached = File("/data/data/com.example/cache/user_$id.json").readText()
            state.value = repository.loadUser(id)
        }
    }
}
