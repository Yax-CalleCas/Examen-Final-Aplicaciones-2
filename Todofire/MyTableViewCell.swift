//
//  MyTableViewCell.swift
//  Todofire
//

import UIKit
import AlamofireImage

final class MyTableViewCell: UITableViewCell {

    @IBOutlet weak var myImage: UIImageView!
    @IBOutlet weak var myLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()

        myImage.contentMode = .scaleAspectFill
        myImage.clipsToBounds = true
        myImage.layer.cornerRadius = 10
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        myImage.af.cancelImageRequest()
        myImage.image = nil
        myLabel.text = nil
    }
}
