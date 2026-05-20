//
//  CameraViewController.swift
//  StudySnap
//
//  Created by Priyanka Bhadrappanavar on 4/9/26.
//

import UIKit
import AVFoundation
import PhotosUI
import PDFKit

class CameraViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var takePhotoButton: UIButton!
    @IBOutlet weak var libraryButton: UIButton!
    @IBOutlet weak var pdfButton: UIButton!
    @IBOutlet weak var generateButton: UIButton!
    @IBOutlet weak var selectedCountLabel: UILabel!
    @IBOutlet weak var thumbnailCollectionView: UICollectionView!
    
    var deck: Deck!
    private var selectedImages: [UIImage] = []
    private let maxImages = 10
    private var currentPDFResult: PDFService.PDFResult?

    private enum InputMode {
        case none
        case photos
        case pdf
    }
    private var inputMode: InputMode = .none
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isGenerating = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent {
            isGenerating = false
        }
    }
        
    private var isGenerating = false
        
    private func setupUI() {
        title = "Add Cards"
        view.backgroundColor = .systemGroupedBackground
        
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .secondarySystemGroupedBackground
        imageView.layer.cornerRadius = 16
        imageView.layer.borderWidth = 1
        imageView.layer.borderColor = UIColor.systemIndigo
            .withAlphaComponent(0.2).cgColor
        imageView.clipsToBounds = true
        imageView.image = UIImage(systemName: "photo.on.rectangle.angled")
        imageView.tintColor = .systemIndigo.withAlphaComponent(0.4)
        
        selectedCountLabel.text = "No photos selected"
        selectedCountLabel.font = .systemFont(ofSize: 13, weight: .medium)
        selectedCountLabel.textColor = .secondaryLabel
        selectedCountLabel.textAlignment = .center
        
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 70, height: 70)
        layout.minimumInteritemSpacing = 8
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        thumbnailCollectionView.collectionViewLayout = layout
        thumbnailCollectionView.backgroundColor = .clear
        thumbnailCollectionView.showsHorizontalScrollIndicator = false
        thumbnailCollectionView.delegate = self
        thumbnailCollectionView.dataSource = self
        thumbnailCollectionView.register(
            ImageThumbnailCell.self,
            forCellWithReuseIdentifier: "ThumbnailCell")
        
        styleButton(takePhotoButton, title: "📷  Camera", color: .systemIndigo)
        styleButton(libraryButton, title: "🖼  Photo Library", color: .systemIndigo)
        styleButton(pdfButton, title: "📄  Upload PDF", color: .systemIndigo)
        styleButton(generateButton,
                    title: "Generate Flashcards →",
                    color: .systemIndigo)
        
        statusLabel.text = "Take photos or upload a PDF of your notes"
        statusLabel.textAlignment = .center
        statusLabel.textColor = .secondaryLabel
        statusLabel.font = .systemFont(ofSize: 13)
        statusLabel.numberOfLines = 0
        
        activityIndicator.hidesWhenStopped = true
        activityIndicator.style = .medium
        activityIndicator.color = .systemIndigo
        
        generateButton.isHidden = true

    }

    private func styleButton(_ button: UIButton,
                              title: String,
                              color: UIColor) {
        button.configuration = nil
        button.setTitle(title, for: .normal)
        button.backgroundColor = color
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white.withAlphaComponent(0.6), for: .disabled)
        button.layer.cornerRadius = 12
        button.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        button.clipsToBounds = true
    }
    
    private func addImage(_ image: UIImage) {
        selectedImages.append(image)
        
        if inputMode == .none {
            inputMode = .photos
            updateButtonStates()
        }
        
        imageView.contentMode = .scaleAspectFill
        imageView.image = selectedImages.first
        
        let count = selectedImages.count
        let remaining = maxImages - count
        
        selectedCountLabel.text = remaining > 0
        ? "\(count) photo\(count == 1 ? "" : "s") selected  •  \(remaining) more allowed"
        : "\(count) photos selected  •  Maximum reached"
        
        generateButton.isHidden = false
        
        takePhotoButton.setTitle(
            remaining > 0 ? "📷  Camera" : "📷  Max Reached",
            for: .normal)
        takePhotoButton.backgroundColor = remaining > 0
        ? .systemIndigo : .systemGray
        takePhotoButton.isEnabled = remaining > 0
        
        libraryButton.isEnabled = remaining > 0
        libraryButton.backgroundColor = remaining > 0
        ? .systemIndigo : .systemGray
        
        thumbnailCollectionView.reloadData()
        statusLabel.text = "Ready to generate • Tap Generate when done"
    }

    @IBAction func pdfTapped() {
        guard inputMode != .photos else {
            showAlert(title: "Cant Upload Pdf",
                      message: "Discard the photos to upload pdf.")
            return
        }
        let documentPicker = UIDocumentPickerViewController(
            forOpeningContentTypes: [.pdf]
        )
        documentPicker.delegate = self
        documentPicker.allowsMultipleSelection = false
        present(documentPicker, animated: true)
    }
    

    @IBAction func takePhotoTapped(_ sender: UIButton) {
        guard inputMode != .pdf else {
            showAlert(title: "Cant Take Photo",
                      message: "Discard the PDF to upload photos.")
            return
        }
        guard selectedImages.count < maxImages else {
            showAlert(title: "Maximum Reached",
                      message: "You can select up to \(maxImages) photos.")
            return
        }
        
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(title: "No Camera",
                      message: "This device doesn't have a camera.")
            return
        }
        
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            presentPicker(sourceType: .camera)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted { self.presentPicker(sourceType: .camera) }
                }
            }
        case .denied, .restricted:
            showSettingsAlert()
        default:
            break
        }
    }
    
    @IBAction func libraryTapped(_ sender: UIButton) {
        guard inputMode != .pdf else {
            showAlert(title: "Cant Upload Photo",
                      message: "Discard the PDF to upload photos.")
                return
            }
        guard selectedImages.count < maxImages else {
            showAlert(title: "Maximum Reached",
                      message: "You can select up to \(maxImages) photos.")
            return
        }
        
        var config = PHPickerConfiguration()
        config.selectionLimit = maxImages - selectedImages.count
        config.filter = .images
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
        
    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.sourceType = sourceType
        present(picker, animated: true)
    }
    
    private func runPipeline(cardCount: Int) {
        setLoading(true, status: "Step 1/2: Extracting text...")
        
        var allExtractedText = ""
        let group = DispatchGroup()
        
        for image in selectedImages {
            group.enter()
            OCRService.shared.extractText(from: image) { text in
                if let text = text, !text.isEmpty {
                    allExtractedText += text + "\n\n"
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
           
            guard !allExtractedText.isEmpty else {
                self.setLoading(false,
                               status: "No text found. Try clearer photos.")
                return
            }
            self.setLoading(true,
                           status: "Step 2/2: Generating \(cardCount) flashcards...")
            
            OpenAIService.shared.generateFlashcards(
                from: allExtractedText,
                count: cardCount,
            
            ) { [weak self] result in
                guard let self = self else { return }

                self.setLoading(false, status: "")
                switch result {
                case .success(let pairs):
                    self.navigateToPreview(with: pairs)
                case .failure(let error):
                    self.showAlert(title: "AI Error",
                                  message: error.localizedDescription)
                }
            }
        }
    }

    private func runPipelineWithText(_ text: String,
                                      cardCount: Int) {
        setLoading(true,
                   status: "Generating \(cardCount)  flashcards...")
        
        OpenAIService.shared.generateFlashcards(
            from: text,
            count: cardCount,
    
        ) { [weak self] result in
            guard let self = self else { return }
            self.isGenerating = false
            self.setLoading(false, status: "")
            self.resetPDFButtons()
            
            
            switch result {
            case .success(let pairs):
                self.navigateToPreview(with: pairs)
            case .failure(let error):
                self.showAlert(title: "AI Error",
                              message: error.localizedDescription)
            }
        }
    }
    
    private func showPDFInfoCard(_ result: PDFService.PDFResult) {
        currentPDFResult = result
        inputMode = .pdf
        updateButtonStates()
        
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(systemName: "doc.text.fill")
        imageView.tintColor = .systemIndigo
        
        
        let truncatedNote = result.wasTruncated
        ? " (first \(result.processedPages) pages)"
        : ""
        statusLabel.text = "📄 \(result.fileName)\n\(result.totalPages) pages\(truncatedNote)"
        statusLabel.numberOfLines = 2
        selectedCountLabel.text = "\(result.fileName) selected"
        showDiscardPDFButton()
        generateButton.isHidden = false
        generateButton.setTitle("Generate Flashcards from PDF ", for: .normal)
    }
    
    private func updateButtonStates() {
        switch inputMode {
        case .none:
            // All enabled
            takePhotoButton.isEnabled = true
               takePhotoButton.backgroundColor = .systemIndigo
               takePhotoButton.alpha = 1.0
               takePhotoButton.setTitle("📷  Camera", for: .normal)
               
               libraryButton.isEnabled = true
               libraryButton.backgroundColor = .systemIndigo
               libraryButton.alpha = 1.0
               libraryButton.setTitle("🖼  Photo Library", for: .normal)
               
               pdfButton.isEnabled = true
               pdfButton.backgroundColor = .systemIndigo
               pdfButton.alpha = 1.0
               pdfButton.setTitle("📄  Upload PDF", for: .normal)
            
        case .photos:
            pdfButton.isEnabled = false
            pdfButton.backgroundColor = .systemGray
            pdfButton.alpha = 0.5
            pdfButton.setTitle("📄  PDF", for: .normal)
            
        case .pdf:
            takePhotoButton.isEnabled = false
            takePhotoButton.backgroundColor = .systemGray
            takePhotoButton.alpha = 0.5

            libraryButton.isEnabled = false
            libraryButton.backgroundColor = .systemGray
            libraryButton.alpha = 0.5

        }
    }

    private func showDiscardPDFButton() {
        let discardButton = UIButton(type: .system)
        discardButton.setImage(UIImage(systemName: "xmark.circle.fill"), for: .normal)
        discardButton.tintColor = .systemRed
        discardButton.backgroundColor = .systemBackground
        discardButton.layer.cornerRadius = 14
        discardButton.clipsToBounds = true
        discardButton.tag = 999
        discardButton.translatesAutoresizingMaskIntoConstraints = false
        discardButton.addTarget(self, action: #selector(discardPDFTapped), for: .touchUpInside)
        view.addSubview(discardButton)
        
        NSLayoutConstraint.activate([
            discardButton.topAnchor.constraint(
                equalTo: imageView.topAnchor, constant: 8),
            discardButton.trailingAnchor.constraint(
                equalTo: imageView.trailingAnchor, constant: -8),
            discardButton.widthAnchor.constraint(equalToConstant: 28),
            discardButton.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    @objc private func discardPDFTapped() {
        let alert = UIAlertController(
            title: "Remove PDF?",
            message: "This will remove the selected PDF.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Remove", style: .destructive) { _ in
            self.discardPDF()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    private func discardPDF() {
        currentPDFResult = nil
        inputMode = .none
        updateButtonStates()
        
        takePhotoButton.setTitle("📷  Camera", for: .normal)
        libraryButton.setTitle("🖼  Photo Library", for: .normal)
        pdfButton.setTitle("📄  Upload PDF", for: .normal)
        selectedCountLabel.text = "No photos or PDF selected"
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(systemName: "photo.on.rectangle.angled")
        imageView.tintColor = .systemIndigo.withAlphaComponent(0.4)
        statusLabel.text = "Take photos or upload a PDF of your notes"
        statusLabel.numberOfLines = 1
        view.subviews.first(where: { $0.tag == 999 })?.removeFromSuperview()
        generateButton.isHidden = true
        resetPDFButtons()
    }

    private func resetPDFButtons() {
        pdfButton.isEnabled = true
        takePhotoButton.isEnabled = selectedImages.count < maxImages
        libraryButton.isEnabled = selectedImages.count < maxImages
    }
    
    @IBAction func generateTapped() {
        guard !isGenerating else { return }
        isGenerating = true
        if let pdfResult = currentPDFResult {
            showCardCountPickerForText(
                pdfResult.text,
                source: "PDF (\(pdfResult.processedPages) pages)"
            )
        } else if !selectedImages.isEmpty {
            showCardCountPickerForText(
                nil,
                source: "\(selectedImages.count) photo\(selectedImages.count == 1 ? "" : "s")"
            )
        }
    }
    
    private func showCardCountPickerForImages() {
        showCardCountPickerForText(nil, source: "photos")
    }

    private func showCardCountPickerForText(_ text: String?, source: String) {
        let alert = UIAlertController(
            title: "How many flashcards?",
            message: "Generate from \(source)",
            preferredStyle: .actionSheet
        )
        
        [5, 10, 15, 20].forEach { count in
            alert.addAction(UIAlertAction(
                title: "\(count) flashcards",
                style: .default
            ) { _ in
                if let text = text {
                    self.runPipelineWithText(text, cardCount: count)
                } else {
                    self.runPipeline(cardCount: count)
                }
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            self.isGenerating = false
            self.resetPDFButtons()
        })
        present(alert, animated: true)
    }

    private func showCardCountPicker(text: String?,
                                      source: String,
                                      difficulty: String) {
        let alert = UIAlertController(
            title: "How many flashcards?",
            message: "Generate from \(source)",
            preferredStyle: .actionSheet
        )
        
        [5, 10, 15, 20].forEach { count in
            alert.addAction(UIAlertAction(
                title: "\(count) flashcards",
                style: .default
            ) { _ in
                if let text = text {
                    self.runPipelineWithText(text,
                                             cardCount: count as! Int)
                } else {
                    self.runPipeline(cardCount: count)
                }
            })
        }
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
            self.isGenerating = false
            self.resetPDFButtons()
        })
        present(alert, animated: true)
    }
    
    private func navigateToPreview(with pairs: [FlashcardPair]) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let previewVC = storyboard.instantiateViewController(
            withIdentifier: "AIPreviewViewController"
        ) as? AIPreviewViewController else { return }
        
        previewVC.flashcardPairs = pairs
        previewVC.deck = deck
        navigationController?.pushViewController(previewVC, animated: true)
    }
    
    private func setLoading(_ loading: Bool, status: String) {
        DispatchQueue.main.async {
            if loading {
                self.activityIndicator.startAnimating()
                self.generateButton.isHidden = true
                self.thumbnailCollectionView.isUserInteractionEnabled = false
                self.view.subviews.first(where: { $0.tag == 999 })?
                    .isUserInteractionEnabled = false
            } else {
                self.activityIndicator.stopAnimating()
                self.generateButton.isHidden = self.selectedImages.isEmpty
                    && self.currentPDFResult == nil
                self.thumbnailCollectionView.isUserInteractionEnabled = true
                self.view.subviews.first(where: { $0.tag == 999 })?
                    .isUserInteractionEnabled = true
            }
            self.statusLabel.text = status
            self.takePhotoButton.isEnabled = !loading
            self.libraryButton.isEnabled = !loading
            self.pdfButton.isEnabled = !loading
        }
    }

    private func showAlert(title: String, message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: title,
                                          message: message,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
    
    private func showSettingsAlert() {
        let alert = UIAlertController(
            title: "Camera Access Denied",
            message: "Please enable camera access in Settings to take photos.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Go to Settings", style: .default) { _ in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(url)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
    
    private func processPDF(at url: URL) {
        imageView.image = UIImage(systemName: "doc.fill")
        imageView.tintColor = .systemIndigo
        
        setLoading(true, status: "Reading PDF...")
        pdfButton.isEnabled = false
        takePhotoButton.isEnabled = false
        libraryButton.isEnabled = false
        
        PDFService.shared.extractText(from: url) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success(let pdfResult):
                self.setLoading(false, status: "")
                self.handlePDFResult(pdfResult)
                
            case .failure(let error):
                self.setLoading(false, status: "")
                self.showAlert(title: "PDF Error",
                              message: error.localizedDescription)
                self.resetPDFButtons()
            }
        }
    }

    private func handlePDFResult(_ result: PDFService.PDFResult) {
        showPDFInfoCard(result)
        
        if result.wasTruncated {
            let alert = UIAlertController(
                title: "Large PDF",
                message: """
                    "\(result.fileName)" has \(result.totalPages) pages.
                    StudySnap processed \(result.processedPages) pages. \
                    For best results, upload one chapter at a time.
                    """,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            alert.addAction(UIAlertAction(title: "Remove PDF",
                                           style: .cancel) { _ in
                self.discardPDF()
            })
            present(alert, animated: true)
        }

    }

}

extension CameraViewController: UIImagePickerControllerDelegate,
                                UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController,
                               didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        dismiss(animated: true)
        guard let image = info[.originalImage] as? UIImage else { return }
        addImage(image)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true)
    }
}

extension CameraViewController: PHPickerViewControllerDelegate {
    
    func picker(_ picker: PHPickerViewController,
                didFinishPicking results: [PHPickerResult]) {
        dismiss(animated: true)
        
        guard !results.isEmpty else { return }
        
        let group = DispatchGroup()
        var newImages: [UIImage] = []
        
        for result in results {
            group.enter()
            result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                if let image = object as? UIImage {
                    newImages.append(image)
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            newImages.forEach { self.addImage($0) }
        }
    }
}

extension CameraViewController: UICollectionViewDataSource,
                                UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return selectedImages.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "ThumbnailCell",
            for: indexPath
        ) as! ImageThumbnailCell
        
        cell.configure(with: selectedImages[indexPath.item])
        
        cell.onDelete = { [weak self] in
            guard let self = self else { return }
            self.selectedImages.remove(at: indexPath.item)
            self.thumbnailCollectionView.reloadData()
            
            let count = self.selectedImages.count
            
            if count == 0 {

                self.inputMode = .none
                self.updateButtonStates()
                
                self.takePhotoButton.setTitle("📷  Camera", for: .normal)
                self.libraryButton.setTitle("🖼  Photo Library", for: .normal)
                self.pdfButton.setTitle("📄  Upload PDF", for: .normal)
                self.pdfButton.alpha = 1.0
                
                self.imageView.image = UIImage(systemName: "photo.on.rectangle.angled")
                self.imageView.tintColor = .systemIndigo.withAlphaComponent(0.4)
                self.statusLabel.text = "Take photos or upload a PDF of your notes"
                self.generateButton.isHidden = true
                self.selectedCountLabel.text = "No photos selected"
            } else {
                self.imageView.image = self.selectedImages.first
                let remaining = self.maxImages - count
                self.selectedCountLabel.text =
                    "\(count) photo\(count == 1 ? "" : "s") selected  •  \(remaining) more allowed"
            }
        }
        
        return cell
    }
}

extension CameraViewController: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController,
                        didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        processPDF(at: url)
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // User cancelled — do nothing
    }
}
