package com.example.remote_kindle

import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioTrack
import android.media.VolumeProvider
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.os.Bundle
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterActivity() {
    private var mediaSession: MediaSession? = null
    private var eventSink: EventChannel.EventSink? = null
    private var audioTrack: AudioTrack? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "remote_kindle/volume").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    setupMediaSession()
                    startSilentAudio()
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                    stopSilentAudio()
                    mediaSession?.release()
                    mediaSession = null
                }
            }
        )
    }

    private fun setupMediaSession() {
        mediaSession = MediaSession(this, "RemoteKindleSession").apply {
            val stateBuilder = PlaybackState.Builder()
                .setActions(PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PLAY_PAUSE or PlaybackState.ACTION_SKIP_TO_NEXT or PlaybackState.ACTION_SKIP_TO_PREVIOUS)
                .setState(PlaybackState.STATE_PLAYING, PlaybackState.PLAYBACK_POSITION_UNKNOWN, 1.0f)
            setPlaybackState(stateBuilder.build())

            setCallback(object : MediaSession.Callback() {
                override fun onSkipToNext() {
                    runOnUiThread { eventSink?.success("volume_up") }
                }
                override fun onSkipToPrevious() {
                    runOnUiThread { eventSink?.success("volume_down") }
                }
                override fun onMediaButtonEvent(mediaButtonIntent: android.content.Intent): Boolean {
                    val keyEvent = mediaButtonIntent.getParcelableExtra<KeyEvent>(android.content.Intent.EXTRA_KEY_EVENT)
                    if (keyEvent != null) {
                        if (keyEvent.action == KeyEvent.ACTION_DOWN && keyEvent.repeatCount == 0) {
                            when (keyEvent.keyCode) {
                                KeyEvent.KEYCODE_MEDIA_NEXT -> runOnUiThread { eventSink?.success("volume_up") }
                                KeyEvent.KEYCODE_MEDIA_PREVIOUS -> runOnUiThread { eventSink?.success("volume_down") }
                            }
                        }
                        // Consume ALL media buttons (like play/pause) so Android doesn't wake the screen
                        return true
                    }
                    return super.onMediaButtonEvent(mediaButtonIntent)
                }
            })

            setPlaybackToRemote(object : VolumeProvider(VOLUME_CONTROL_RELATIVE, 100, 50) {
                override fun onAdjustVolume(direction: Int) {
                    runOnUiThread {
                        if (direction == 1) {
                            eventSink?.success("volume_up")
                        } else if (direction == -1) {
                            eventSink?.success("volume_down")
                        }
                    }
                    // Do not call setCurrentVolume. Using RELATIVE prevents the Volume UI from appearing and waking the screen.
                }
            })
            
            isActive = true
        }
    }

    private fun startSilentAudio() {
        if (audioTrack != null) return
        
        val audioManager = getSystemService(AUDIO_SERVICE) as AudioManager
        audioManager.requestAudioFocus(null, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN)

        val sampleRate = 44100
        val bufferSize = AudioTrack.getMinBufferSize(sampleRate, AudioFormat.CHANNEL_OUT_MONO, AudioFormat.ENCODING_PCM_16BIT)
        if (bufferSize == AudioTrack.ERROR || bufferSize == AudioTrack.ERROR_BAD_VALUE) return
        
        audioTrack = AudioTrack(
            AudioManager.STREAM_MUSIC,
            sampleRate,
            AudioFormat.CHANNEL_OUT_MONO,
            AudioFormat.ENCODING_PCM_16BIT,
            bufferSize,
            AudioTrack.MODE_STREAM
        )
        audioTrack?.play()
        
        Thread {
            val buffer = ShortArray(bufferSize)
            while (audioTrack?.playState == AudioTrack.PLAYSTATE_PLAYING) {
                audioTrack?.write(buffer, 0, buffer.size)
            }
        }.start()
    }

    private fun stopSilentAudio() {
        audioTrack?.stop()
        audioTrack?.release()
        audioTrack = null
        
        val audioManager = getSystemService(AUDIO_SERVICE) as AudioManager
        audioManager.abandonAudioFocus(null)
    }

    override fun onKeyDown(keyCode: Int, event: android.view.KeyEvent?): Boolean {
        if (keyCode == android.view.KeyEvent.KEYCODE_VOLUME_DOWN) {
            eventSink?.success("volume_down")
            return true
        }
        if (keyCode == android.view.KeyEvent.KEYCODE_VOLUME_UP) {
            eventSink?.success("volume_up")
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    override fun onKeyUp(keyCode: Int, event: android.view.KeyEvent?): Boolean {
        if (keyCode == android.view.KeyEvent.KEYCODE_VOLUME_DOWN || keyCode == android.view.KeyEvent.KEYCODE_VOLUME_UP) {
            return true
        }
        return super.onKeyUp(keyCode, event)
    }

    override fun onDestroy() {
        super.onDestroy()
        stopSilentAudio()
        mediaSession?.release()
    }
}
