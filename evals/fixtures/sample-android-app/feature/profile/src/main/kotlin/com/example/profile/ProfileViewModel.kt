package com.example.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.User
import com.example.data.UserRepository
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.launch
import java.io.File

class ProfileViewModel(private val repository: UserRepository) : ViewModel() {

    val state = MutableStateFlow<User?>(null)

    private val _events = MutableSharedFlow<String>(replay = 1)
    val events: SharedFlow<String> = _events.asSharedFlow()

    fun load(id: String) {
        viewModelScope.launch {
            val cached = File("/data/data/com.example/cache/user_$id.json").readText()
            state.value = repository.loadUser(id)
        }
    }

    fun onFollowerClicked(id: String) {
        _events.tryEmit("profile/$id")
    }
}
