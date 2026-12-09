plugins { id("com.android.library"); kotlin("android") }

dependencies {
    implementation(project(":core:data-api"))
    implementation(project(":core:data-impl"))
    implementation(libs.compose.material3)
}
