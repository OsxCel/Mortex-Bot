package com.privateagent.private_agent

import android.content.Context
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties

/** AES-256/GCM secret storage. The AES key never leaves Android Keystore. */
internal class MortexSecureStorage(context: Context) {
    private val preferences = context.getSharedPreferences(
        "mortex_keystore_secrets", Context.MODE_PRIVATE
    )
    private val keyAlias = "mortex_secret_aes_v1"
    private val androidKeyStore = "AndroidKeyStore"

    @Synchronized
    fun write(name: String, value: String) {
        require(isAllowedKey(name)) { "Unsupported secret key" }
        if (value.isEmpty()) {
            preferences.edit().remove(name).apply()
            return
        }
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateKey())
        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
        val encrypted = cipher.doFinal(value.toByteArray(Charsets.UTF_8))
        val payload = cipher.iv + encrypted
        check(preferences.edit().putString(name, Base64.encodeToString(payload, Base64.NO_WRAP)).commit()) {
            "Could not persist encrypted secret"
        }
    }

    @Synchronized
    fun read(name: String): String? {
        require(isAllowedKey(name)) { "Unsupported secret key" }
        val encoded = preferences.getString(name, null) ?: return null
        val payload = Base64.decode(encoded, Base64.NO_WRAP)
        require(payload.size > 12) { "Invalid encrypted secret payload" }
        val iv = payload.copyOfRange(0, 12)
        val ciphertext = payload.copyOfRange(12, payload.size)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateKey(), GCMParameterSpec(128, iv))
        cipher.updateAAD(name.toByteArray(Charsets.UTF_8))
        return String(cipher.doFinal(ciphertext), Charsets.UTF_8)
    }

    @Synchronized
    fun delete(name: String) {
        require(isAllowedKey(name)) { "Unsupported secret key" }
        preferences.edit().remove(name).apply()
    }

    private fun isAllowedKey(name: String): Boolean =
        name == "ai_api_key" || name == "telegram_token"

    private fun getOrCreateKey(): SecretKey {
        val store = KeyStore.getInstance(androidKeyStore).apply { load(null) }
        val existing = store.getKey(keyAlias, null) as? SecretKey
        if (existing != null) return existing

        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, androidKeyStore)
        generator.init(
            KeyGenParameterSpec.Builder(
                keyAlias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                .setKeySize(256)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build()
        )
        return generator.generateKey()
    }
}
