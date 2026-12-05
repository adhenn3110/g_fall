package com.peakysoftware.plugin_wifi_connect

import android.annotation.SuppressLint
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkInfo
import android.net.NetworkRequest
import android.net.wifi.WifiConfiguration
import android.net.wifi.WifiManager
import android.net.wifi.WifiNetworkSpecifier
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PatternMatcher
import android.os.PatternMatcher.PATTERN_PREFIX
import android.util.Log

import androidx.annotation.NonNull
import androidx.annotation.RequiresApi

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

import java.util.concurrent.atomic.AtomicBoolean


/** PluginWifiConnectPlugin */
class PluginWifiConnectPlugin : FlutterPlugin, MethodCallHandler {

    companion object {
        private const val TAG = "GFALL_WIFI"
    }

    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    // ============================================================
    // ANDROID 10+
    // ============================================================

    private var networkCallback:
        ConnectivityManager.NetworkCallback? = null

    private var networkCallbackRegistered = false

    private var connectedNetwork: Network? = null

    // ============================================================
    // ANDROID < 29
    // ============================================================

    private var networkId: Int? = null

    // ============================================================
    // CONNECTIVITY MANAGER
    // ============================================================

    private val connectivityManager:
        ConnectivityManager by lazy(
            LazyThreadSafetyMode.NONE
        ) {

        context.getSystemService(
            Context.CONNECTIVITY_SERVICE
        ) as ConnectivityManager
    }

    // ============================================================
    // WIFI MANAGER
    // ============================================================

    private val wifiManager:
        WifiManager by lazy(
            LazyThreadSafetyMode.NONE
        ) {

        context.getSystemService(
            Context.WIFI_SERVICE
        ) as WifiManager
    }

    // ============================================================
    // FLUTTER ENGINE
    // ============================================================

    override fun onAttachedToEngine(
        @NonNull flutterPluginBinding:
        FlutterPlugin.FlutterPluginBinding
    ) {

        context =
            flutterPluginBinding.applicationContext

        channel =
            MethodChannel(
                flutterPluginBinding.binaryMessenger,
                "plugin_wifi_connect"
            )

        channel.setMethodCallHandler(this)

        Log.d(
            TAG,
            "PluginWifiConnectPlugin ATTACHED"
        )
    }

    // ============================================================
    // METHOD CALL
    // ============================================================

    override fun onMethodCall(
        @NonNull call: MethodCall,
        @NonNull result: Result
    ) {

        Log.d(
            TAG,
            "Method dipanggil: ${call.method}"
        )

        when (call.method) {

            // ====================================================
            // DISCONNECT
            // ====================================================

            "disconnect" -> {

                if (
                    Build.VERSION.SDK_INT >=
                    Build.VERSION_CODES.Q
                ) {

                    result.success(
                        disconnect()
                    )

                } else {

                    disconnect(result)
                }

                return
            }

            // ====================================================
            // GET SSID
            // ====================================================

            "getSSID" -> {

                result.success(
                    getSSID()
                )

                return
            }

            // ====================================================
            // CONNECT OPEN NETWORK
            // ====================================================

            "connect" -> {

                val ssid =
                    call.argument<String>(
                        "ssid"
                    )

                if (ssid == null) {

                    Log.e(
                        TAG,
                        "SSID kosong"
                    )

                    result.success(false)
                    return
                }

                Log.d(
                    TAG,
                    "connect() SSID=$ssid"
                )

                if (
                    Build.VERSION.SDK_INT >=
                    Build.VERSION_CODES.Q
                ) {

                    try {

                        val specifier =
                            WifiNetworkSpecifier.Builder()
                                .setSsid(ssid)
                                .build()

                        connect(
                            specifier,
                            result
                        )

                    } catch (e: Exception) {

                        Log.e(
                            TAG,
                            "Gagal membuat WifiNetworkSpecifier",
                            e
                        )

                        result.success(false)
                    }

                } else {

                    val wifiConfig =
                        createWifiConfig(
                            ssid
                        )

                    connect(
                        wifiConfig,
                        result
                    )
                }

                return
            }

            // ====================================================
            // PREFIX CONNECT
            // ====================================================

            "prefixConnect" -> {

                val ssid =
                    call.argument<String>(
                        "ssid"
                    )

                if (ssid == null) {

                    result.success(false)
                    return
                }

                Log.d(
                    TAG,
                    "prefixConnect() SSID=$ssid"
                )

                if (
                    Build.VERSION.SDK_INT >=
                    Build.VERSION_CODES.Q
                ) {

                    try {

                        val specifier =
                            WifiNetworkSpecifier.Builder()
                                .setSsidPattern(
                                    PatternMatcher(
                                        ssid,
                                        PATTERN_PREFIX
                                    )
                                )
                                .build()

                        connect(
                            specifier,
                            result
                        )

                    } catch (e: Exception) {

                        Log.e(
                            TAG,
                            "Gagal prefixConnect",
                            e
                        )

                        result.success(false)
                    }

                } else {

                    val wifiConfig =
                        createWifiConfig(
                            ssid
                        )

                    connectByPrefix(
                        ssid,
                        wifiConfig,
                        result
                    )
                }

                return
            }

            // ====================================================
            // SECURE CONNECT
            // ====================================================

            "secureConnect" -> {

                val ssid =
                    call.argument<String>(
                        "ssid"
                    )

                val password =
                    call.argument<String>(
                        "password"
                    )

                val isWep =
                    call.argument<Boolean>(
                        "isWep"
                    )

                val isWpa3 =
                    call.argument<Boolean>(
                        "isWpa3"
                    )

                val isHidden =
                    call.argument<Boolean>(
                        "isHidden"
                    )

                Log.d(
                    TAG,
                    "============================================"
                )

                Log.d(
                    TAG,
                    "secureConnect()"
                )

                Log.d(
                    TAG,
                    "SSID=$ssid"
                )

                Log.d(
                    TAG,
                    "Android SDK=${Build.VERSION.SDK_INT}"
                )

                if (
                    ssid == null ||
                    password == null ||
                    isWep == null
                ) {

                    Log.e(
                        TAG,
                        "Parameter secureConnect tidak lengkap"
                    )

                    result.success(false)
                    return
                }

                // ------------------------------------------------
                // WEP / ANDROID < 10
                // ------------------------------------------------

                if (
                    isWep ||
                    Build.VERSION.SDK_INT <
                    Build.VERSION_CODES.Q
                ) {

                    Log.d(
                        TAG,
                        "Menggunakan WifiConfiguration"
                    )

                    val wifiConfig =
                        if (isWep) {

                            createWEPConfig(
                                ssid,
                                password
                            )

                        } else {

                            createWifiConfig(
                                ssid,
                                password
                            )
                        }

                    connect(
                        wifiConfig,
                        result
                    )

                    return
                }

                // ------------------------------------------------
                // ANDROID 10+
                // ------------------------------------------------

                Log.d(
                    TAG,
                    "Menggunakan WifiNetworkSpecifier"
                )

                try {

                    val builder =
                        WifiNetworkSpecifier.Builder()
                            .setSsid(ssid)

                    if (
                        isWpa3 == true
                    ) {

                        Log.d(
                            TAG,
                            "Security = WPA3"
                        )

                        builder.setWpa3Passphrase(
                            password
                        )

                    } else {

                        Log.d(
                            TAG,
                            "Security = WPA2"
                        )

                        builder.setWpa2Passphrase(
                            password
                        )
                    }

                    if (
                        isHidden == true
                    ) {

                        Log.d(
                            TAG,
                            "SSID hidden = true"
                        )

                        builder.setIsHiddenSsid(
                            true
                        )
                    }

                    val specifier =
                        builder.build()

                    connect(
                        specifier,
                        result
                    )

                } catch (e: Exception) {

                    Log.e(
                        TAG,
                        "Gagal membuat WifiNetworkSpecifier",
                        e
                    )

                    result.success(false)
                }

                return
            }

            // ====================================================
            // SECURE PREFIX CONNECT
            // ====================================================

            "securePrefixConnect" -> {

                val ssid =
                    call.argument<String>(
                        "ssid"
                    )

                val password =
                    call.argument<String>(
                        "password"
                    )

                val isWep =
                    call.argument<Boolean>(
                        "isWep"
                    )

                val isWpa3 =
                    call.argument<Boolean>(
                        "isWpa3"
                    )

                if (
                    ssid == null ||
                    password == null ||
                    isWep == null
                ) {

                    result.success(false)
                    return
                }

                Log.d(
                    TAG,
                    "securePrefixConnect() SSID=$ssid"
                )

                if (
                    isWep ||
                    Build.VERSION.SDK_INT <
                    Build.VERSION_CODES.Q
                ) {

                    val wifiConfig =
                        if (isWep) {

                            createWEPConfig(
                                ssid,
                                password
                            )

                        } else {

                            createWifiConfig(
                                ssid,
                                password
                            )
                        }

                    connectByPrefix(
                        ssid,
                        wifiConfig,
                        result
                    )

                    return
                }

                try {

                    val builder =
                        WifiNetworkSpecifier.Builder()
                            .setSsidPattern(
                                PatternMatcher(
                                    ssid,
                                    PATTERN_PREFIX
                                )
                            )

                    if (
                        isWpa3 == true
                    ) {

                        builder.setWpa3Passphrase(
                            password
                        )

                    } else {

                        builder.setWpa2Passphrase(
                            password
                        )
                    }

                    val specifier =
                        builder.build()

                    connect(
                        specifier,
                        result
                    )

                } catch (e: Exception) {

                    Log.e(
                        TAG,
                        "Gagal securePrefixConnect",
                        e
                    )

                    result.success(false)
                }

                return
            }

            // ====================================================
            // UNKNOWN
            // ====================================================

            else -> {

                Log.e(
                    TAG,
                    "Method tidak dikenal: ${call.method}"
                )

                result.notImplemented()
                return
            }
        }
    }

    // ============================================================
    // DETACH
    // ============================================================

    override fun onDetachedFromEngine(
        @NonNull binding:
        FlutterPlugin.FlutterPluginBinding
    ) {

        Log.d(
            TAG,
            "PluginWifiConnectPlugin DETACHED"
        )

        if (
            Build.VERSION.SDK_INT >=
            Build.VERSION_CODES.Q
        ) {

            safelyUnregisterNetworkCallback()

            try {

                connectivityManager
                    .bindProcessToNetwork(
                        null
                    )

            } catch (e: Exception) {

                Log.e(
                    TAG,
                    "Gagal melepas network binding",
                    e
                )
            }
        }

        channel.setMethodCallHandler(null)
    }

    // ============================================================
    // ANDROID < 29
    // PREFIX CONNECT
    // ============================================================

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    private fun connectByPrefix(
        @NonNull ssidPrefix: String,
        @NonNull config: WifiConfiguration,
        @NonNull result: Result
    ) {

        val wifiScanReceiver =
            object : BroadcastReceiver() {

                override fun onReceive(
                    context: Context?,
                    intent: Intent?
                ) {

                    val ssid =
                        getNearbySsid(
                            ssidPrefix
                        )

                    if (ssid != null) {

                        connect(
                            config.apply {

                                SSID =
                                    "\"" +
                                    ssid +
                                    "\""
                            },
                            result
                        )

                    } else {

                        result.success(false)
                    }

                    try {

                        context?.unregisterReceiver(
                            this
                        )

                    } catch (_: Exception) {
                    }
                }
            }

        val intentFilter =
            IntentFilter()

        intentFilter.addAction(
            WifiManager.SCAN_RESULTS_AVAILABLE_ACTION
        )

        context.registerReceiver(
            wifiScanReceiver,
            intentFilter
        )

        val scanStarted =
            wifiManager.startScan()

        if (!scanStarted) {

            wifiScanReceiver.onReceive(
                null,
                null
            )
        }
    }

    // ============================================================
    // GET NEARBY SSID
    // ============================================================

    @SuppressLint("MissingPermission")
    private fun getNearbySsid(
        @NonNull ssidPrefix: String
    ): String? {

        val results =
            wifiManager.scanResults

        return results
            .filter {
                it.SSID.startsWith(
                    ssidPrefix
                )
            }
            .maxByOrNull {
                it.level
            }
            ?.SSID
    }

    // ============================================================
    // WIFI CONFIG OPEN
    // ============================================================

    @Suppress("DEPRECATION")
    private fun createWifiConfig(
        @NonNull ssid: String
    ): WifiConfiguration {

        return WifiConfiguration().apply {

            SSID =
                "\"" +
                ssid +
                "\""

            allowedKeyManagement.set(
                WifiConfiguration.KeyMgmt.NONE
            )

            allowedProtocols.set(
                WifiConfiguration.Protocol.RSN
            )

            allowedProtocols.set(
                WifiConfiguration.Protocol.WPA
            )

            allowedAuthAlgorithms.clear()

            allowedPairwiseCiphers.set(
                WifiConfiguration.PairwiseCipher.CCMP
            )

            allowedPairwiseCiphers.set(
                WifiConfiguration.PairwiseCipher.TKIP
            )

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.WEP40
            )

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.WEP104
            )

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.CCMP
            )

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.TKIP
            )
        }
    }

    // ============================================================
    // WIFI CONFIG WPA
    // ============================================================

    @Suppress("DEPRECATION")
    private fun createWifiConfig(
        @NonNull ssid: String,
        @NonNull password: String
    ): WifiConfiguration {

        return createWifiConfig(
            ssid
        ).apply {

            preSharedKey =
                "\"" +
                password +
                "\""

            status =
                WifiConfiguration.Status.ENABLED

            allowedKeyManagement.clear()

            allowedKeyManagement.set(
                WifiConfiguration.KeyMgmt.WPA_PSK
            )
        }
    }

    // ============================================================
    // WIFI CONFIG WEP
    // ============================================================

    @Suppress("DEPRECATION")
    private fun createWEPConfig(
        @NonNull ssid: String,
        @NonNull password: String
    ): WifiConfiguration {

        return createWifiConfig(
            ssid
        ).apply {

            wepKeys[0] =
                "\"" +
                password +
                "\""

            wepTxKeyIndex = 0

            allowedGroupCiphers.clear()

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.WEP40
            )

            allowedGroupCiphers.set(
                WifiConfiguration.GroupCipher.WEP104
            )

            allowedAuthAlgorithms.set(
                WifiConfiguration.AuthAlgorithm.OPEN
            )

            allowedAuthAlgorithms.set(
                WifiConfiguration.AuthAlgorithm.SHARED
            )
        }
    }

    // ============================================================
    // ANDROID < 29 CONNECT
    // ============================================================

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    private fun connect(
        @NonNull wifiConfiguration:
        WifiConfiguration,
        @NonNull result: Result
    ) {

        Log.d(
            TAG,
            "CONNECT Android < 10"
        )

        val network =
            wifiManager.addNetwork(
                wifiConfiguration
            )

        if (network == -1) {

            Log.e(
                TAG,
                "wifiManager.addNetwork() gagal"
            )

            result.success(false)
            return
        }

        wifiManager.saveConfiguration()

        val wifiChangeReceiver =
            object : BroadcastReceiver() {

                var count = 0

                override fun onReceive(
                    context: Context?,
                    intent: Intent?
                ) {

                    count++

                    val info =
                        intent?.getParcelableExtra<NetworkInfo>(
                            WifiManager.EXTRA_NETWORK_INFO
                        )

                    if (
                        info != null &&
                        info.isConnected
                    ) {

                        if (
                            info.extraInfo ==
                            wifiConfiguration.SSID ||
                            getSSID() ==
                            wifiConfiguration.SSID
                        ) {

                            result.success(true)

                            try {

                                context?.unregisterReceiver(
                                    this
                                )

                            } catch (_: Exception) {
                            }

                        } else if (
                            count > 1
                        ) {

                            result.success(false)

                            try {

                                context?.unregisterReceiver(
                                    this
                                )

                            } catch (_: Exception) {
                            }
                        }
                    }
                }
            }

        val intentFilter =
            IntentFilter()

        intentFilter.addAction(
            WifiManager.NETWORK_STATE_CHANGED_ACTION
        )

        context.registerReceiver(
            wifiChangeReceiver,
            intentFilter
        )

        wifiManager.enableNetwork(
            network,
            true
        )

        networkId =
            network
    }

    // ============================================================
    // ANDROID 10+ CONNECT
    // ============================================================

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun connect(
        @NonNull specifier:
        WifiNetworkSpecifier,
        @NonNull result: Result
    ) {

        Log.d(
            TAG,
            "================================================"
        )

        Log.d(
            TAG,
            "MULAI CONNECT ANDROID 10+"
        )

        Log.d(
            TAG,
            "Android SDK = ${Build.VERSION.SDK_INT}"
        )

        // --------------------------------------------------------
        // HAPUS CALLBACK LAMA
        // --------------------------------------------------------

        safelyUnregisterNetworkCallback()

        connectedNetwork =
            null

        // --------------------------------------------------------
        // FLAG RESULT
        // --------------------------------------------------------

        val resultSent =
            AtomicBoolean(false)

        // --------------------------------------------------------
        // NETWORK REQUEST
        // --------------------------------------------------------

        val request =
            try {

                NetworkRequest.Builder()
                    .addTransportType(
                        NetworkCapabilities.TRANSPORT_WIFI
                    )
                    .removeCapability(
                        NetworkCapabilities.NET_CAPABILITY_INTERNET
                    )
                    .setNetworkSpecifier(
                        specifier
                    )
                    .build()

            } catch (e: Exception) {

                Log.e(
                    TAG,
                    "GAGAL membuat NetworkRequest",
                    e
                )

                result.success(false)
                return
            }

        Log.d(
            TAG,
            "NetworkRequest berhasil dibuat"
        )

        // --------------------------------------------------------
        // NETWORK CALLBACK
        // --------------------------------------------------------

        val callback =
            object :
                ConnectivityManager.NetworkCallback() {

                override fun onAvailable(
                    network: Network
                ) {

                    super.onAvailable(
                        network
                    )

                    Log.d(
                        TAG,
                        "============================================"
                    )

                    Log.d(
                        TAG,
                        "onAvailable() TERPANGGIL"
                    )

                    Log.d(
                        TAG,
                        "Network = $network"
                    )

                    connectedNetwork =
                        network

                    // ------------------------------------------------
                    // BIND PROCESS KE ESP32
                    // ------------------------------------------------

                    try {

                        val bindSuccess =
                            connectivityManager
                                .bindProcessToNetwork(
                                    network
                                )

                        Log.d(
                            TAG,
                            "bindProcessToNetwork = $bindSuccess"
                        )

                    } catch (e: Exception) {

                        Log.e(
                            TAG,
                            "bindProcessToNetwork GAGAL",
                            e
                        )
                    }

                    // ------------------------------------------------
                    // KIRIM HASIL KE FLUTTER
                    // ------------------------------------------------

                    if (
                        resultSent.compareAndSet(
                            false,
                            true
                        )
                    ) {

                        Log.d(
                            TAG,
                            "Mengirim result.success(true)"
                        )

                        result.success(true)
                    }

                    Log.d(
                        TAG,
                        "Wi-Fi G-Fall tersedia"
                    )

                    Log.d(
                        TAG,
                        "Callback tetap aktif"
                    )

                    Log.d(
                        TAG,
                        "============================================"
                    )
                }

                override fun onUnavailable() {

                    super.onUnavailable()

                    Log.e(
                        TAG,
                        "============================================"
                    )

                    Log.e(
                        TAG,
                        "onUnavailable() TERPANGGIL"
                    )

                    if (
                        resultSent.compareAndSet(
                            false,
                            true
                        )
                    ) {

                        Log.e(
                            TAG,
                            "Mengirim result.success(false)"
                        )

                        result.success(false)
                    }

                    Log.e(
                        TAG,
                        "============================================"
                    )
                }

                override fun onLost(
                    network: Network
                ) {

                    super.onLost(
                        network
                    )

                    Log.e(
                        TAG,
                        "onLost() Network=$network"
                    )

                    if (
                        connectedNetwork ==
                        network
                    ) {

                        connectedNetwork =
                            null

                        try {

                            connectivityManager
                                .bindProcessToNetwork(
                                    null
                                )

                            Log.d(
                                TAG,
                                "Binding network dilepas"
                            )

                        } catch (e: Exception) {

                            Log.e(
                                TAG,
                                "Gagal melepas binding",
                                e
                            )
                        }
                    }
                }

                override fun onCapabilitiesChanged(
                    network: Network,
                    networkCapabilities:
                    NetworkCapabilities
                ) {

                    super.onCapabilitiesChanged(
                        network,
                        networkCapabilities
                    )

                    Log.d(
                        TAG,
                        "onCapabilitiesChanged()"
                    )

                    Log.d(
                        TAG,
                        "Capabilities=$networkCapabilities"
                    )
                }
            }

        // --------------------------------------------------------
        // SIMPAN CALLBACK
        // --------------------------------------------------------

        networkCallback =
            callback

        networkCallbackRegistered =
            false

        // --------------------------------------------------------
        // REQUEST NETWORK
        // --------------------------------------------------------

        try {

            Log.d(
                TAG,
                "Memanggil ConnectivityManager.requestNetwork()..."
            )

            val handler =
                Handler(
                    Looper.getMainLooper()
                )

            /*
             * requestNetwork() akan mendaftarkan callback.
             *
             * Flag dibuat TRUE setelah requestNetwork()
             * berhasil dipanggil.
             */

            connectivityManager.requestNetwork(
                request,
                callback,
                handler
            )

            networkCallbackRegistered =
                true

            Log.d(
                TAG,
                "requestNetwork() BERHASIL"
            )

            Log.d(
                TAG,
                "Menunggu onAvailable() / onUnavailable()..."
            )

        } catch (e: SecurityException) {

            Log.e(
                TAG,
                "SECURITY EXCEPTION saat requestNetwork()",
                e
            )

            networkCallbackRegistered =
                false

            networkCallback =
                null

            connectedNetwork =
                null

            if (
                resultSent.compareAndSet(
                    false,
                    true
                )
            ) {

                result.success(false)
            }

        } catch (e: IllegalArgumentException) {

            Log.e(
                TAG,
                "ILLEGAL ARGUMENT saat requestNetwork()",
                e
            )

            networkCallbackRegistered =
                false

            networkCallback =
                null

            connectedNetwork =
                null

            if (
                resultSent.compareAndSet(
                    false,
                    true
                )
            ) {

                result.success(false)
            }

        } catch (e: Exception) {

            Log.e(
                TAG,
                "EXCEPTION saat requestNetwork()",
                e
            )

            networkCallbackRegistered =
                false

            networkCallback =
                null

            connectedNetwork =
                null

            if (
                resultSent.compareAndSet(
                    false,
                    true
                )
            ) {

                result.success(false)
            }
        }
    }

    // ============================================================
    // SAFE UNREGISTER
    // ============================================================

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun safelyUnregisterNetworkCallback() {

        val callback =
            networkCallback

        if (callback == null) {

            networkCallbackRegistered =
                false

            connectedNetwork =
                null

            Log.d(
                TAG,
                "Tidak ada callback lama"
            )

            return
        }

        Log.d(
            TAG,
            "Mencoba unregister callback lama..."
        )

        /*
         * Hanya unregister apabila callback memang
         * sudah berhasil didaftarkan.
         */

        if (
            networkCallbackRegistered
        ) {

            try {

                connectivityManager
                    .unregisterNetworkCallback(
                        callback
                    )

                Log.d(
                    TAG,
                    "Callback berhasil di-unregister"
                )

            } catch (
                e: IllegalArgumentException
            ) {

                Log.d(
                    TAG,
                    "Callback sudah tidak terdaftar"
                )

            } catch (
                e: Exception
            ) {

                Log.e(
                    TAG,
                    "Error unregister callback",
                    e
                )
            }

        } else {

            Log.d(
                TAG,
                "Callback belum terdaftar, tidak melakukan unregister"
            )
        }

        networkCallback =
            null

        networkCallbackRegistered =
            false

        connectedNetwork =
            null
    }

    // ============================================================
    // DISCONNECT ANDROID 10+
    // ============================================================

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun disconnect(): Boolean {

        Log.d(
            TAG,
            "DISCONNECT Android 10+"
        )

        val hadCallback =
            networkCallback != null

        safelyUnregisterNetworkCallback()

        try {

            connectivityManager
                .bindProcessToNetwork(
                    null
                )

            Log.d(
                TAG,
                "Process binding dilepas"
            )

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Gagal melepas process binding",
                e
            )
        }

        connectedNetwork =
            null

        return hadCallback
    }

    // ============================================================
    // DISCONNECT ANDROID < 29
    // ============================================================

    @SuppressLint("MissingPermission")
    @Suppress("DEPRECATION")
    private fun disconnect(
        @NonNull result: Result
    ) {

        val network =
            networkId

        if (network == null) {

            result.success(false)
            return
        }

        val wifiChangeReceiver =
            object : BroadcastReceiver() {

                override fun onReceive(
                    context: Context?,
                    intent: Intent?
                ) {

                    val info =
                        intent?.getParcelableExtra<NetworkInfo>(
                            WifiManager.EXTRA_NETWORK_INFO
                        )

                    if (
                        info != null &&
                        !info.isConnected
                    ) {

                        result.success(true)

                        try {

                            context?.unregisterReceiver(
                                this
                            )

                        } catch (_: Exception) {
                        }
                    }
                }
            }

        val intentFilter =
            IntentFilter()

        intentFilter.addAction(
            WifiManager.NETWORK_STATE_CHANGED_ACTION
        )

        context.registerReceiver(
            wifiChangeReceiver,
            intentFilter
        )

        wifiManager.removeNetwork(
            network
        )

        wifiManager.reconnect()

        networkId =
            null
    }

    // ============================================================
    // GET SSID
    // ============================================================

    @SuppressLint("MissingPermission")
    private fun getSSID(): String {

        return try {

            wifiManager
                .connectionInfo
                .ssid

        } catch (e: Exception) {

            Log.e(
                TAG,
                "Gagal mendapatkan SSID",
                e
            )

            ""
        }
    }
}