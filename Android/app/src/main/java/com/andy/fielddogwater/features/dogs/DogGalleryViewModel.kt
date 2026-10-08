package com.andy.fielddogwater.features.dogs

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.andy.fielddogwater.catalog.DogCatalog
import com.andy.fielddogwater.data.repository.UserProfileRepository
import com.andy.fielddogwater.domain.model.Dog
import com.andy.fielddogwater.domain.model.DogRarity
import com.andy.fielddogwater.domain.model.DogUnlockStatus
import com.andy.fielddogwater.domain.usecase.AdoptEncounteredDogUseCase
import com.andy.fielddogwater.domain.usecase.GetAvailableEncounterDogUseCase
import com.andy.fielddogwater.domain.usecase.GetDogCollectionUseCase
import com.andy.fielddogwater.domain.usecase.GetSelectedCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.SelectCompanionDogUseCase
import com.andy.fielddogwater.domain.usecase.UnlockDogUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

data class DogGalleryUiState(
    val dogs: List<DogUnlockStatus> = emptyList(),
    val filteredDogs: List<DogUnlockStatus> = emptyList(),
    val selectedFilter: DogRarity? = null,
    val currentCompanion: Dog? = null,
    val adoptedCount: Int = 0,
    val totalCount: Int = 0,
    val selectedDetailDog: DogUnlockStatus? = null,
    val pendingEncounterDog: Dog? = null
)

class DogGalleryViewModel(
    private val getDogCollectionUseCase: GetDogCollectionUseCase,
    private val getSelectedCompanionDogUseCase: GetSelectedCompanionDogUseCase,
    private val selectCompanionDogUseCase: SelectCompanionDogUseCase,
    private val unlockDogUseCase: UnlockDogUseCase,
    private val getAvailableEncounterDogUseCase: GetAvailableEncounterDogUseCase,
    private val adoptEncounteredDogUseCase: AdoptEncounteredDogUseCase? = null,
    private val userProfileRepository: UserProfileRepository? = null
) : ViewModel() {

    private val _selectedFilter = MutableStateFlow<DogRarity?>(null)
    private val _selectedDetailDog = MutableStateFlow<DogUnlockStatus?>(null)
    private val _pendingEncounterDog = MutableStateFlow<Dog?>(null)

    init {
        // Sync pending encounter dog from UserProfile if available
        userProfileRepository?.let { repo ->
            viewModelScope.launch {
                repo.getUserProfileFlow().collect { profile ->
                    val pendingId = profile?.pendingEncounterDogId
                    if (!pendingId.isNullOrBlank()) {
                        _pendingEncounterDog.value = DogCatalog.findDogById(pendingId)
                    } else if (_pendingEncounterDog.value != null && profile?.pendingEncounterDogId == null) {
                        _pendingEncounterDog.value = null
                    }
                }
            }
        }
    }

    val uiState: StateFlow<DogGalleryUiState> = combine(
        getDogCollectionUseCase(),
        getSelectedCompanionDogUseCase(),
        _selectedFilter,
        _selectedDetailDog,
        _pendingEncounterDog
    ) { dogList, companion, filter, detailDog, encounterDog ->
        val filtered = if (filter == null) dogList else dogList.filter { it.dog.rarity == filter }
        val adopted = dogList.count { it.isUnlocked }

        DogGalleryUiState(
            dogs = dogList,
            filteredDogs = filtered,
            selectedFilter = filter,
            currentCompanion = companion,
            adoptedCount = adopted,
            totalCount = dogList.size,
            selectedDetailDog = detailDog,
            pendingEncounterDog = encounterDog
        )
    }.stateIn(
        scope = viewModelScope,
        started = SharingStarted.WhileSubscribed(5000),
        initialValue = DogGalleryUiState()
    )

    fun onFilterSelected(rarity: DogRarity?) {
        _selectedFilter.value = rarity
    }

    fun showDogDetail(dogStatus: DogUnlockStatus) {
        _selectedDetailDog.value = dogStatus
    }

    fun dismissDetail() {
        _selectedDetailDog.value = null
    }

    fun selectCompanion(dogId: String) {
        viewModelScope.launch {
            selectCompanionDogUseCase(dogId)
            _selectedDetailDog.value = null
        }
    }

    fun triggerEncounterNextDog() {
        viewModelScope.launch {
            val nextDog = getAvailableEncounterDogUseCase()
            if (nextDog != null) {
                _pendingEncounterDog.value = nextDog
            }
        }
    }

    fun adoptEncounteredDog() {
        val dogToAdopt = _pendingEncounterDog.value ?: return
        viewModelScope.launch {
            if (adoptEncounteredDogUseCase != null) {
                adoptEncounteredDogUseCase.invoke(dogToAdopt.id)
            } else {
                val success = unlockDogUseCase(dogToAdopt.id)
                if (success) {
                    selectCompanionDogUseCase(dogToAdopt.id)
                }
            }
            _pendingEncounterDog.value = null
        }
    }

    fun dismissEncounter() {
        _pendingEncounterDog.value = null
    }
}
