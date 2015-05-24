//
//  FilesView_iPhone.h
//  BE ON AIR
//
//  Created by Alexander Troitsky on 18.05.15.
//  Copyright (c) 2015 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellRecords.h"

@protocol FilesDelegate;
@interface FilesView_iPhone : UITableViewController
{
    IBOutlet CellRecords *cellRecords;
}
@property(nonatomic, unsafe_unretained) id <FilesDelegate> delegate;

@end



@protocol FilesDelegate <NSObject>

- (void)setFile:(NSURL*) fileURL;

@end