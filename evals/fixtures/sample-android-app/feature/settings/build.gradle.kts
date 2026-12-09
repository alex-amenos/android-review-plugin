plugins { id("com.android.library"); kotlin("android") }

dependencies {
    implementation(project(":core:data-api"))
    implementation(libs.compose.material3)
}
