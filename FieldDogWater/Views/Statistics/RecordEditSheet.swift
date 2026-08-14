//
//  RecordEditSheet.swift
//  FieldDogWater
//
//  Created by Chan Chun Chieh on 2026/8/14.
//

import SwiftUI

public struct RecordEditSheet: View {
    public let record: WaterRecord
    @ObservedObject var viewModel: HydrationViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var amountText: String = ""
    @State private var selectedDrinkID: String = "water"
    @State private var recordDate: Date = Date()
    @State private var note: String = ""
    
    public init(record: WaterRecord, viewModel: HydrationViewModel) {
        self.record = record
        self.viewModel = viewModel
        _amountText = State(initialValue: String(Int(record.amountML)))
        _selectedDrinkID = State(initialValue: record.drinkTypeID ?? "water")
        _recordDate = State(initialValue: record.timestamp)
        _note = State(initialValue: record.note ?? "")
    }
    
    public var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("飲水量")) {
                    HStack {
                        TextField("毫升", text: $amountText)
                            .keyboardType(.numberPad)
                            .font(.title3.weight(.bold))
                        Text("ml")
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section(header: Text("飲品種類")) {
                    Picker("選擇飲品", selection: $selectedDrinkID) {
                        ForEach(DrinkCatalog.allDrinks) { drink in
                            HStack {
                                Image(systemName: drink.icon)
                                Text(drink.name)
                            }
                            .tag(drink.id)
                        }
                    }
                }
                
                Section(header: Text("時間與備註")) {
                    DatePicker("時間", selection: $recordDate, displayedComponents: [.date, .hourAndMinute])
                    TextField("備註", text: $note)
                }
                
                Section {
                    Button(role: .destructive) {
                        AppHaptics.tap()
                        viewModel.deleteRecord(record)
                        dismiss()
                    } label: {
                        HStack {
                            Spacer()
                            Text("刪除此筆記錄")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("編輯飲水記錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("儲存") {
                        if let amount = Double(amountText), amount > 0 {
                            AppHaptics.tap()
                            viewModel.updateRecord(
                                record: record,
                                newAmount: amount,
                                newTimestamp: recordDate,
                                newDrinkTypeID: selectedDrinkID,
                                newNote: note.isEmpty ? nil : note
                            )
                        }
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(AppTheme.waterBlue)
                }
            }
        }
    }
}
