//
//  SavedDataView_iPad.h
//  Speakermate
//
//  Created by Alexander Troitsky on 24.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CustomHeader.h"
#import "CellRecords.h"
#import "AudioView_iPad.h"
#import <AudioToolbox/AudioToolbox.h>
#import "LocalizationSystem.h"

@interface SavedDataView_iPad : UIViewController<UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, AudioViewDelegate, UITextFieldDelegate>
{
    NSMutableArray *recordsArray;
    IBOutlet UITableView *recordsTable;
    IBOutlet CellRecords *cellRecords;
    
    NSString *header;
    AudioView_iPad *audioView;
    
    BOOL personalHotspotMode;
    
    int keyboardHeight;
    
}

@property (nonatomic, strong) NSString *header;
@property(nonatomic,retain) NSMutableArray *recordsArray;

@end
