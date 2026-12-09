package com.example.profile

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.remember
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import com.example.data.User
import com.example.data.UserRepository

@Composable
fun ProfileScreen(viewModel: ProfileViewModel, repository: UserRepository, followers: List<User>) {
    val user = viewModel.state.collectAsState().value
    val sorted = remember { followers.sortedBy { it.name } }

    Column {
        Image(painter = painterResource(R.drawable.avatar), contentDescription = null)
        Text(text = user?.name ?: "", color = Color(0xFF1A73E8))
        LazyColumn {
            items(sorted) { follower ->
                Text(follower.name)
            }
        }
    }
}
