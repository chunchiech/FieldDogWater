package com.andy.fielddogwater.data.repository

import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.local.dao.AwayDogDao
import com.andy.fielddogwater.data.local.dao.UnlockedDogDao
import com.andy.fielddogwater.data.local.dao.UserProfileDao
import com.andy.fielddogwater.data.local.entity.AwayDogEntity
import com.andy.fielddogwater.data.local.entity.UnlockedDogEntity
import kotlinx.coroutines.CoroutineDispatcher
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flowOf
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext

/**
 * Every blocking Room call is dispatched to [ioDispatcher] (default [Dispatchers.IO])
 * so that no database access can ever run on the main thread. Room throws
 * IllegalStateException("Cannot access database on the main thread") otherwise.
 *
 * The dispatcher is injectable so tests can supply a deterministic one.
 */
class DogRepository(
    private val unlockedDogDao: UnlockedDogDao,
    private val userProfileDao: UserProfileDao,
    private val awayDogDao: AwayDogDao? = null,
    private val ioDispatcher: CoroutineDispatcher = Dispatchers.IO
) {

    init {
        // Preserve the original contract: the default companion (Little White) is
        // seeded by the time the constructor returns. The work is executed on
        // [ioDispatcher], never on the main thread, so Room's main-thread guard holds.
        runBlocking(ioDispatcher) {
            if (!unlockedDogDao.isDogUnlockedSync(DogCatalog.littleWhiteDog.id)) {
                unlockedDogDao.unlockDog(UnlockedDogEntity(DogCatalog.littleWhiteDog.id))
            }
        }
    }

    fun getUnlockedDogIdsFlow(): Flow<Set<String>> {
        return unlockedDogDao.getAllUnlockedDogsFlow().map { entities ->
            val set = entities.map { it.dogId }.toMutableSet()
            // Special Corgi is always available
            set.add(DogCatalog.corgiMiniatureDog.id)
            set
        }
    }

    suspend fun getUnlockedDogIdsSync(): Set<String> {
        val list = withContext(ioDispatcher) {
            unlockedDogDao.getAllUnlockedDogIdsSync().toMutableSet()
        }
        list.add(DogCatalog.corgiMiniatureDog.id)
        return list
    }

    suspend fun isDogUnlockedSync(dogId: String): Boolean {
        if (dogId == DogCatalog.corgiMiniatureDog.id) return true
        return withContext(ioDispatcher) { unlockedDogDao.isDogUnlockedSync(dogId) }
    }

    suspend fun unlockDog(dogId: String): Boolean {
        // Special Corgi is not unlocked via general pool
        if (dogId == DogCatalog.corgiMiniatureDog.id) return false
        return withContext(ioDispatcher) {
            if (unlockedDogDao.isDogUnlockedSync(dogId)) return@withContext false
            unlockedDogDao.unlockDog(UnlockedDogEntity(dogId))
            true
        }
    }

    fun getSelectedDogIdFlow(): Flow<String> {
        return userProfileDao.getProfileFlow().map { profile ->
            profile?.selectedDogId ?: DogCatalog.littleWhiteDog.id
        }
    }

    suspend fun selectCompanionDog(dogId: String): Boolean {
        // Dogs currently away in the field cannot be selected as companion
        if (isDogAwaySync(dogId)) return false

        return withContext(ioDispatcher) {
            val current = userProfileDao.getProfile() ?: return@withContext false
            userProfileDao.insertOrUpdate(current.copy(selectedDogId = dogId))
            true
        }
    }

    // ==========================================
    // Phase 4: Away / Return Methods
    // ==========================================

    fun getAwayDogIdsFlow(): Flow<Set<String>> {
        val dao = awayDogDao ?: return flowOf(emptySet())
        return dao.getAllAwayDogsFlow().map { list ->
            list.map { it.dogId }.toSet()
        }
    }

    suspend fun getAwayDogIdsSync(): List<String> =
        withContext(ioDispatcher) { awayDogDao?.getAllAwayDogIdsSync() ?: emptyList() }

    suspend fun isDogAwaySync(dogId: String): Boolean {
        if (dogId == DogCatalog.corgiMiniatureDog.id) return false
        return withContext(ioDispatcher) { awayDogDao?.isDogAwaySync(dogId) ?: false }
    }

    suspend fun sendDogToAway(dogId: String, timestamp: Long = System.currentTimeMillis()): Boolean {
        // Corgi can NEVER be sent to away
        if (dogId == DogCatalog.corgiMiniatureDog.id) return false
        val dao = awayDogDao ?: return false
        return withContext(ioDispatcher) {
            dao.insertAwayDog(AwayDogEntity(dogId = dogId, awayAt = timestamp))
            true
        }
    }

    suspend fun returnDogFromAway(dogId: String): Boolean {
        val dao = awayDogDao ?: return false
        return withContext(ioDispatcher) {
            dao.removeAwayDog(dogId)
            true
        }
    }
}
