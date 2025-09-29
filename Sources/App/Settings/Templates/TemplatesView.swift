import SwiftUI

struct TemplatesView: View {
    @Environment(TemplateStore.self) private var templateStore

    var body: some View {
        List {
            Section("默认模板") {
                ForEach(templateStore.templates.filter { $0.isDefault }) { template in
                    TemplateRow(template: template)
                }
            }
            Section("自定义模板") {
                ForEach(templateStore.templates.filter { !$0.isDefault }) { template in
                    TemplateRow(template: template)
                }
            }
        }
        .navigationTitle("新建文件模板")
    }
}

private struct TemplateRow: View {
    let template: FileTemplate

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(template.displayName)
                Text(template.uniformTypeIdentifier)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(".\(template.fileExtension)")
                .monospaced()
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

