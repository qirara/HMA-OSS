package icu.nullptr.hidemyapplist.util

object SuUtils {

    fun execPrivileged(cmd: String): Boolean {
        return try {
            // Pass the whole command as one argument of `su -c`. The single string form
            // splits it on spaces, so su implementations that only take the first token
            // after -c (e.g. KernelSU's) would run `rm` alone, and the glob is never expanded.
            val exec = Runtime.getRuntime().exec(arrayOf("su", "-c", cmd))
            exec.waitFor()
            return exec.exitValue() == 0
        } catch (_: Throwable) {
            false
        }
    }
}
